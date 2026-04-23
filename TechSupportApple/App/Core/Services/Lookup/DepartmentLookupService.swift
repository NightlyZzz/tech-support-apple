import Foundation

protocol DepartmentLookupService {
    func fetchDepartments() async throws -> [AppDepartment]
}
