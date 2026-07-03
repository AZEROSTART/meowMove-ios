//
//  HealthKitManager.swift
//  mymiao
//

import HealthKit
import Combine

class HealthKitManager: ObservableObject {
    static let shared = HealthKitManager()

    private let store = HKHealthStore()

    // 今日数据
    @Published var todaySteps: Int = 0
    @Published var todayCalories: Int = 0
    @Published var todayExerciseMinutes: Int = 0
    @Published var todayHeartRate: Int = 0
    @Published var todayDistanceKm: Double = 0
    @Published var todayPace: String = "--'--\""

    // 本周数据
    @Published var weeklySteps: Int = 0
    @Published var weeklyCalories: Int = 0
    @Published var weeklyExerciseMinutes: Int = 0
    @Published var weeklyDistanceKm: Double = 0

    @Published var isAuthorized: Bool = false
    @Published var authorizationDenied: Bool = false

    private let readTypes: Set<HKObjectType> = {
        var types = Set<HKObjectType>()
        let ids: [HKQuantityTypeIdentifier] = [
            .stepCount,
            .activeEnergyBurned,
            .appleExerciseTime,
            .heartRate,
            .distanceWalkingRunning
        ]
        for id in ids {
            types.insert(HKQuantityType(id))
        }
        return types
    }()

    // appleExerciseTime 是系统只读类型，不能写入，用 HKWorkout 代替
    private var writeTypes: Set<HKSampleType> {
        Set([
            HKQuantityType(.stepCount),
            HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.heartRate),
            HKQuantityType(.distanceWalkingRunning),
            HKWorkoutType.workoutType()
        ])
    }

    private init() {}

    func requestAuthorization() {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        // 只请求读权限，写权限在 DEBUG 写入时单独请求
        store.requestAuthorization(toShare: nil, read: readTypes) { [weak self] success, _ in
            DispatchQueue.main.async {
                self?.isAuthorized = success
                self?.authorizationDenied = !success
                if success { self?.fetchAll() }
            }
        }
    }

#if DEBUG
    // 写入测试数据，调用后自动刷新
    func injectTestData(
        steps: Double = 8420,
        calories: Double = 342,
        exerciseMinutes: Double = 38,
        heartRate: Double = 128,
        distanceKm: Double = 4.2
    ) {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        store.requestAuthorization(toShare: writeTypes, read: readTypes) { [weak self] success, _ in
            guard let self, success else { return }
            let now = Date()
            let start = Calendar.current.startOfDay(for: now)

            var samples: [HKSample] = []

            func qty(_ id: HKQuantityTypeIdentifier, _ value: Double, _ unit: HKUnit) -> HKQuantitySample {
                HKQuantitySample(type: HKQuantityType(id),
                                 quantity: HKQuantity(unit: unit, doubleValue: value),
                                 start: start, end: now)
            }

            samples.append(qty(.stepCount,              steps,    .count()))
            samples.append(qty(.activeEnergyBurned,     calories, .kilocalorie()))
            samples.append(qty(.distanceWalkingRunning, distanceKm, .meterUnit(with: .kilo)))
            // 心率需要 count/min 单位，且 start != end
            samples.append(HKQuantitySample(
                type: HKQuantityType(.heartRate),
                quantity: HKQuantity(unit: HKUnit(from: "count/min"), doubleValue: heartRate),
                start: now.addingTimeInterval(-60), end: now
            ))
            // appleExerciseTime 不可写，用 HKWorkout 模拟运动时长
            if exerciseMinutes > 0 {
                let workoutEnd = now
                let workoutStart = now.addingTimeInterval(-exerciseMinutes * 60)
                let workout = HKWorkout(
                    activityType: .walking,
                    start: workoutStart,
                    end: workoutEnd,
                    duration: exerciseMinutes * 60,
                    totalEnergyBurned: HKQuantity(unit: .kilocalorie(), doubleValue: calories * 0.8),
                    totalDistance: HKQuantity(unit: .meterUnit(with: .kilo), doubleValue: distanceKm),
                    metadata: nil
                )
                samples.append(workout)
            }

            self.store.save(samples) { [weak self] _, _ in
                DispatchQueue.main.async { self?.fetchAll() }
            }
        }
    }

    func clearTodayData() {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        let now = Date()
        let start = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: now)
        // 只删可写类型
        let ids: [HKQuantityTypeIdentifier] = [.stepCount, .activeEnergyBurned, .heartRate, .distanceWalkingRunning]
        let group = DispatchGroup()
        for id in ids {
            group.enter()
            let query = HKSampleQuery(sampleType: HKQuantityType(id), predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { [weak self] _, samples, _ in
                guard let self, let samples else { group.leave(); return }
                self.store.delete(samples) { _, _ in group.leave() }
            }
            store.execute(query)
        }
        // 删 Workout
        group.enter()
        let workoutQuery = HKSampleQuery(sampleType: HKWorkoutType.workoutType(), predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { [weak self] _, samples, _ in
            guard let self, let samples else { group.leave(); return }
            self.store.delete(samples) { _, _ in group.leave() }
        }
        store.execute(workoutQuery)

        group.notify(queue: .main) { [weak self] in self?.fetchAll() }
    }
#endif

    func fetchAll() {
        fetchTodaySteps()
        fetchTodayCalories()
        fetchTodayExerciseMinutes()
        fetchTodayHeartRate()
        fetchTodayDistance()
        fetchWeeklySteps()
        fetchWeeklyCalories()
        fetchWeeklyExerciseMinutes()
        fetchWeeklyDistance()
    }

    // 将今日 HealthKit 数据同步到后端（幂等：date 级别 device_activity_id 去重）
    func syncTodayToBackend() async {
        guard AuthManager.shared.isLoggedIn else { return }
        let dateStr = {
            let f = DateFormatter()
            f.dateFormat = "yyyy-MM-dd"
            return f.string(from: Date())
        }()
        let nowISO = ISO8601DateFormatter().string(from: Date())
        var records: [ActivityRecordInput] = []
        if todaySteps > 0 {
            records.append(ActivityRecordInput(
                source: "healthkit",
                activityType: "steps",
                value: Double(todaySteps),
                deviceActivityId: "HK-steps-\(dateStr)",
                occurredAt: nowISO
            ))
        }
        if todayExerciseMinutes > 0 {
            records.append(ActivityRecordInput(
                source: "healthkit",
                activityType: "active_minutes",
                value: Double(todayExerciseMinutes),
                deviceActivityId: "HK-active-\(dateStr)",
                occurredAt: nowISO
            ))
        }
        guard !records.isEmpty else { return }
        do {
            _ = try await ActivityService.upload(records)
        } catch {
            // 静默失败：联调时可查看后台日志
            print("[HealthKit sync] \(error)")
        }
    }

    // MARK: - 今日

    private func fetchTodaySteps() {
        fetchSum(.stepCount, unit: .count(), period: .today) { [weak self] value in
            self?.todaySteps = Int(value)
        }
    }

    private func fetchTodayCalories() {
        fetchSum(.activeEnergyBurned, unit: .kilocalorie(), period: .today) { [weak self] value in
            self?.todayCalories = Int(value)
        }
    }

    private func fetchTodayExerciseMinutes() {
        fetchSum(.appleExerciseTime, unit: .minute(), period: .today) { [weak self] value in
            self?.todayExerciseMinutes = Int(value)
        }
    }

    private func fetchTodayDistance() {
        fetchSum(.distanceWalkingRunning, unit: .meterUnit(with: .kilo), period: .today) { [weak self] value in
            guard let self else { return }
            self.todayDistanceKm = value
            // 配速：每公里分钟数
            if value > 0.1 && self.todayExerciseMinutes > 0 {
                let minPerKm = Double(self.todayExerciseMinutes) / value
                let mins = Int(minPerKm)
                let secs = Int((minPerKm - Double(mins)) * 60)
                self.todayPace = String(format: "%d'%02d\"", mins, secs)
            }
        }
    }

    private func fetchTodayHeartRate() {
        let type = HKQuantityType(.heartRate)
        let predicate = HKQuery.predicateForSamples(withStart: Calendar.current.startOfDay(for: .now), end: .now)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: 1, sortDescriptors: [sort]) { [weak self] _, samples, _ in
            guard let sample = samples?.first as? HKQuantitySample else { return }
            let bpm = sample.quantity.doubleValue(for: HKUnit(from: "count/min"))
            DispatchQueue.main.async { self?.todayHeartRate = Int(bpm) }
        }
        store.execute(query)
    }

    // MARK: - 本周

    private func fetchWeeklySteps() {
        fetchSum(.stepCount, unit: .count(), period: .week) { [weak self] value in
            self?.weeklySteps = Int(value)
        }
    }

    private func fetchWeeklyCalories() {
        fetchSum(.activeEnergyBurned, unit: .kilocalorie(), period: .week) { [weak self] value in
            self?.weeklyCalories = Int(value)
        }
    }

    private func fetchWeeklyExerciseMinutes() {
        fetchSum(.appleExerciseTime, unit: .minute(), period: .week) { [weak self] value in
            self?.weeklyExerciseMinutes = Int(value)
        }
    }

    private func fetchWeeklyDistance() {
        fetchSum(.distanceWalkingRunning, unit: .meterUnit(with: .kilo), period: .week) { [weak self] value in
            self?.weeklyDistanceKm = value
        }
    }

    // MARK: - 通用求和

    private enum Period { case today, week }

    private func fetchSum(_ identifier: HKQuantityTypeIdentifier, unit: HKUnit, period: Period, completion: @escaping (Double) -> Void) {
        let type = HKQuantityType(identifier)
        let now = Date()
        let start: Date
        switch period {
        case .today: start = Calendar.current.startOfDay(for: now)
        case .week:  start = Calendar.current.date(from: Calendar.current.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now))!
        }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: now)
        let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
            let value = result?.sumQuantity()?.doubleValue(for: unit) ?? 0
            DispatchQueue.main.async { completion(value) }
        }
        store.execute(query)
    }
}
