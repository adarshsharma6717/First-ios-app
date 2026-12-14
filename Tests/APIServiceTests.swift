import XCTest
@testable import MyFirstiOsProject

final class APIServiceTests: XCTestCase {
    func testSuccessfulPeopleResponse() async throws {
        let json = """
        {"count":1,"next":null,"previous":null,"results":[
          {"name":"Luke Skywalker","gender":"male","birth_year":"19BBY","height":"172","url":"https://swapi.py4e.com/api/people/1/"}
        ]}
        """
        let session = URLSession.mock(data: Data(json.utf8), statusCode: 200)
        let response = try await APIService(session: session).fetchPeople()
        XCTAssertEqual(response.results.first?.name, "Luke Skywalker")
    }

    func testInvalidHTTPStatus() async {
        let session = URLSession.mock(data: Data(), statusCode: 500)
        do {
            _ = try await APIService(session: session).fetchPeople()
            XCTFail("Expected requestFailed")
        } catch let error as APIError {
            XCTAssertEqual(error, .requestFailed(statusCode: 500))
        } catch {
            XCTFail("Unexpected error")
        }
    }

    func testInvalidJSON() async {
        let session = URLSession.mock(data: Data("not json".utf8), statusCode: 200)
        do {
            _ = try await APIService(session: session).fetchPeople()
            XCTFail("Expected decoding failure")
        } catch let error as APIError {
            XCTAssertEqual(error, .decodingFailed)
        } catch {
            XCTFail("Unexpected error")
        }
    }
}

private extension URLSession {
    static func mock(data: Data, statusCode: Int) -> URLSession {
        URLProtocolMock.data = data
        URLProtocolMock.statusCode = statusCode
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [URLProtocolMock.self]
        return URLSession(configuration: configuration)
    }
}

private final class URLProtocolMock: URLProtocol {
    static var data = Data()
    static var statusCode = 200

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let response = HTTPURLResponse(url: request.url ?? URL(fileURLWithPath: "/"),
                                       statusCode: Self.statusCode,
                                       httpVersion: nil,
                                       headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Self.data)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
