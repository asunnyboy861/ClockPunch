import Foundation

@Observable
final class PTOBalanceManager {
    var accrualRatePerPayPeriod: Double
    var payPeriodsPerYear: Int
    var maxCarryOverHours: Double

    init(accrualRatePerPayPeriod: Double = 3.33, payPeriodsPerYear: Int = 26, maxCarryOverHours: Double = 40) {
        self.accrualRatePerPayPeriod = accrualRatePerPayPeriod
        self.payPeriodsPerYear = payPeriodsPerYear
        self.maxCarryOverHours = maxCarryOverHours
    }

    func currentBalance(employee: Employee, year: Int, allRequests: [PTORequest]) -> PTODetail {
        let yearRequests = allRequests.filter {
            $0.employee?.id == employee.id &&
            Calendar.current.component(.year, from: $0.startDate) == year &&
            $0.status == .approved
        }

        let vacationUsed = yearRequests.filter { $0.type == .vacation }.reduce(0) { $0 + $1.totalHours }
        let sickUsed = yearRequests.filter { $0.type == .sick }.reduce(0) { $0 + $1.totalHours }
        let personalUsed = yearRequests.filter { $0.type == .personal }.reduce(0) { $0 + $1.totalHours }

        let yearAccrued = accrualRatePerPayPeriod * Double(payPeriodsPerYear)
        let vacationRemaining = max(0, yearAccrued - vacationUsed)

        return PTODetail(
            vacationAccrued: yearAccrued,
            vacationUsed: vacationUsed,
            vacationRemaining: vacationRemaining,
            sickUsed: sickUsed,
            personalUsed: personalUsed
        )
    }
}

struct PTODetail {
    let vacationAccrued: Double
    let vacationUsed: Double
    let vacationRemaining: Double
    let sickUsed: Double
    let personalUsed: Double
}
