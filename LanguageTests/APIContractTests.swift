import Foundation
import Testing
@testable import App

struct APIContractTests {
    @Test func decodeList() throws {
        let json = """
        {"success":true,"data":[{"id":"0db4781c","date":"26/11/2026","word":"Upset","translations":["Decepcionado","Molesto"],"gamy":1}],"pagination":{"page":1,"pageSize":20,"totalItems":1,"totalPages":1}}
        """
        let page = try JSONDecoder().decode(LanguageNotesPage.self, from: Data(json.utf8))
        #expect(page.success)
        #expect(page.data.first?.id == "0db4781c")
        #expect(page.data.first?.translations == ["Decepcionado", "Molesto"])
        #expect(!page.pagination.hasNextPage)
    }
    @Test func mockWithoutURLs() throws {
        let config = try AppConfiguration(values: ["DATA_SOURCE": "mock"])
        #expect(config.dataSource == .mock)
    }
    @Test func remoteRejectsPlaceholder() {
        #expect(throws: LanguageNotesError.invalidConfiguration) {
            try AppConfiguration(values: ["DATA_SOURCE": "remote", "LIST_URL": "https://example.com/api/list"])
        }
    }
}
