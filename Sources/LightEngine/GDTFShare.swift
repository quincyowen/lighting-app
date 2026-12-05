import Foundation
#if os(Linux) && canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// GDTF Share's public API. Each user signs in with their own account.
/// The API documentation allows a console to log in, list revisions, and download a file.
/// Calls are not made unless the user supplies credentials. Passwords stay in the request body.
public enum GDTFShare {
    public static let attribution = "Powered by GDTF"
    public static let loginURL = URL(string: "https://gdtf-share.com/apis/public/login.php")!
    public static let listURL = URL(string: "https://gdtf-share.com/apis/public/getList.php")!
    public static let downloadURL = URL(string: "https://gdtf-share.com/apis/public/downloadFile.php")!

    public static func loginRequest(user: String, password: String) -> URLRequest {
        var request = URLRequest(url: loginURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: String] = ["user": user, "password": password]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        return request
    }

    public static func listRequest(cookie: String) -> URLRequest {
        var request = URLRequest(url: listURL)
        request.httpMethod = "GET"
        request.setValue(cookie, forHTTPHeaderField: "Cookie")
        return request
    }

    public static func downloadRequest(revision: Int, cookie: String) -> URLRequest {
        var components = URLComponents(url: downloadURL, resolvingAgainstBaseURL: false)!
        components.queryItems = [URLQueryItem(name: "rid", value: String(revision))]
        var request = URLRequest(url: components.url!)
        request.httpMethod = "GET"
        request.setValue(cookie, forHTTPHeaderField: "Cookie")
        return request
    }
}
