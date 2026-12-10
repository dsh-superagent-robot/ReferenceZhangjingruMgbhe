// Architecture: PortsAndAdapters
// Layer: Data

import Foundation
import Combine

@MainActor
final class NewsPTRStore: ObservableObject, @unchecked Sendable {
    static let sourcesKeyPTRValue = "AirNewsSourcesKey#"

    @Published private(set) var selectedPTRChannelIDs: [String]
    @Published private(set) var articlesPTRValue: [NewsPTRArticle] = []
    @Published private(set) var isLoadingPTRValue = false
    @Published var errorPTRValue: String?
    @Published private(set) var hasPTRLoaded = false
    @Published private(set) var isPTRUsingSampleContent = false

    private let defaultsPTRValue: UserDefaults
    private let sessionPTRValue: URLSession

    init(defaultsPTRValue: UserDefaults = .standard) {
        self.defaultsPTRValue = defaultsPTRValue
        self.selectedPTRChannelIDs = defaultsPTRValue.stringArray(forKey: NewsPTRStore.sourcesKeyPTRValue) ?? []
        let configurationPTRValue = URLSessionConfiguration.default
        configurationPTRValue.timeoutIntervalForRequest = 10
        configurationPTRValue.requestCachePolicy = .useProtocolCachePolicy
        self.sessionPTRValue = URLSession(configuration: configurationPTRValue)
    }

    var hasPTRSelectedChannels: Bool {
        !selectedPTRChannelIDs.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.isEmpty
    }

    func setPTRSelectedChannels(_ channelIDsPTRValue: [String]) {
        selectedPTRChannelIDs = channelIDsPTRValue
        defaultsPTRValue.set(channelIDsPTRValue, forKey: NewsPTRStore.sourcesKeyPTRValue)
    }

    func togglePTRChannel(_ channelPTRValue: NewsPTRChannel) {
        if let indexPTRValue = selectedPTRChannelIDs.firstIndex(of: channelPTRValue.id) {
            selectedPTRChannelIDs.remove(at: indexPTRValue)
        } else {
            selectedPTRChannelIDs.append(channelPTRValue.id)
        }
        setPTRSelectedChannels(selectedPTRChannelIDs)
    }

    func channelPTRName(_ identifierPTRValue: String) -> String {
        NewsPTRCatalog.channelsPTRValue.first { $0.id == identifierPTRValue }?.namePTRValue ?? identifierPTRValue
    }

    func loadPTRArticles(
        queryPTRValue: String? = nil,
        configurationPTRValue: ServicePTRConfiguration,
        languagePTRCode: String
    ) async {
        guard !isLoadingPTRValue else { return }
        isLoadingPTRValue = true
        errorPTRValue = nil
        defer {
            isLoadingPTRValue = false
            hasPTRLoaded = true
        }
        let trimmedPTRQuery = queryPTRValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if configurationPTRValue.hasPTRNewsCredential {
            do {
                isPTRUsingSampleContent = false
                articlesPTRValue = try await fetchPTRRemoteArticles(
                    queryPTRValue: trimmedPTRQuery,
                    configurationPTRValue: configurationPTRValue,
                    languagePTRCode: languagePTRCode
                )
                return
            } catch {
                errorPTRValue = "加载新闻失败，请稍后重试。"
                articlesPTRValue = []
                return
            }
        }
        // 未配置新闻服务时使用应用内置的示例内容。
        isPTRUsingSampleContent = true
        var samplePTRValue = NewsPTRCatalog.sampleArticlesPTRValue.filter { articlePTRValue in
            if selectedPTRChannelIDs.isEmpty { return false }
            return !Set(articlePTRValue.channelPTRIDs).isDisjoint(with: Set(selectedPTRChannelIDs))
        }
        if !trimmedPTRQuery.isEmpty {
            samplePTRValue = samplePTRValue.filter { articlePTRValue in
                articlePTRValue.titlePTRValue.localizedCaseInsensitiveContains(trimmedPTRQuery)
                    || articlePTRValue.summaryPTRValue.localizedCaseInsensitiveContains(trimmedPTRQuery)
                    || articlePTRValue.bodyPTRValue.localizedCaseInsensitiveContains(trimmedPTRQuery)
            }
        }
        articlesPTRValue = samplePTRValue.sorted { $0.publishedPTRAt > $1.publishedPTRAt }
    }

    private func fetchPTRRemoteArticles(
        queryPTRValue: String,
        configurationPTRValue: ServicePTRConfiguration,
        languagePTRCode: String
    ) async throws -> [NewsPTRArticle] {
        guard var componentsPTRValue = URLComponents(string: configurationPTRValue.newsPTREndpoint) else {
            throw AppPTRError.translationPTRNetwork
        }
        var endpointPTRPath = componentsPTRValue.path
        if !endpointPTRPath.hasSuffix("/") { endpointPTRPath += "/" }
        if !endpointPTRPath.hasSuffix("v2/") { endpointPTRPath += "v2/" }
        componentsPTRValue.path = endpointPTRPath + "top-headlines"
        var queryItemsPTRValue = [
            URLQueryItem(name: "pageSize", value: "20"),
            URLQueryItem(name: "page", value: "1"),
            URLQueryItem(name: "language", value: String(languagePTRCode.prefix(2)))
        ]
        if !selectedPTRChannelIDs.isEmpty {
            queryItemsPTRValue.append(URLQueryItem(name: "sources", value: selectedPTRChannelIDs.joined(separator: ",")))
        } else if let regionPTRValue = Locale.current.region?.identifier {
            queryItemsPTRValue.append(URLQueryItem(name: "country", value: regionPTRValue))
        }
        if !queryPTRValue.isEmpty {
            queryItemsPTRValue.removeAll { $0.name == "page" }
            queryItemsPTRValue.append(URLQueryItem(name: "query", value: queryPTRValue))
        }
        queryItemsPTRValue.append(URLQueryItem(name: "apiKey", value: configurationPTRValue.newsPTRAPIKey))
        componentsPTRValue.queryItems = queryItemsPTRValue
        guard let urlPTRValue = componentsPTRValue.url else { throw AppPTRError.translationPTRNetwork }
        var requestPTRValue = URLRequest(url: urlPTRValue)
        requestPTRValue.setValue(configurationPTRValue.newsPTRAPIKey, forHTTPHeaderField: "apiKey")
        let (dataPTRValue, responsePTRValue) = try await sessionPTRValue.data(for: requestPTRValue)
        guard let httpPTRValue = responsePTRValue as? HTTPURLResponse, httpPTRValue.statusCode == 200 else {
            throw AppPTRError.translationPTRNetwork
        }
        guard let jsonPTRValue = try? JSONSerialization.jsonObject(with: dataPTRValue) as? [String: Any],
              let articlesPTRValue = jsonPTRValue["articles"] as? [[String: Any]] else {
            throw AppPTRError.emptyPTRTranslation
        }
        let formatterPTRValue = ISO8601DateFormatter()
        return articlesPTRValue.compactMap { articlePTRValue in
            guard let titlePTRValue = articlePTRValue["title"] as? String else { return nil }
            let sourcePTRValue = (articlePTRValue["source"] as? [String: Any])?["name"] as? String ?? "新闻"
            let urlPTRValue = articlePTRValue["url"] as? String ?? ""
            let summaryPTRValue = articlePTRValue["description"] as? String ?? ""
            let bodyPTRValue = articlePTRValue["content"] as? String ?? summaryPTRValue
            let publishedPTRValue = (articlePTRValue["publishedAt"] as? String).flatMap { formatterPTRValue.date(from: $0) } ?? Date()
            return NewsPTRArticle(
                id: urlPTRValue.isEmpty ? UUID().uuidString : urlPTRValue,
                titlePTRValue: titlePTRValue,
                summaryPTRValue: summaryPTRValue,
                sourcePTRValue: sourcePTRValue,
                urlPTRValue: urlPTRValue,
                publishedPTRAt: publishedPTRValue,
                bodyPTRValue: bodyPTRValue,
                translatedPTRTitle: "",
                translatedPTRBody: "",
                channelPTRIDs: selectedPTRChannelIDs,
                symbolPTRName: "newspaper"
            )
        }
    }
}
