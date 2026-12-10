// Architecture: PortsAndAdapters
// Layer: Domain

import Foundation

struct NewsPTRChannel: Identifiable, Hashable, Sendable {
    let id: String
    let namePTRValue: String
    let isGoogleNewsPTRValue: Bool
}

struct NewsPTRArticle: Identifiable, Hashable, Sendable {
    let id: String
    let titlePTRValue: String
    let summaryPTRValue: String
    let sourcePTRValue: String
    let urlPTRValue: String
    let publishedPTRAt: Date
    let bodyPTRValue: String
    let translatedPTRTitle: String
    let translatedPTRBody: String
    let channelPTRIDs: [String]
    let symbolPTRName: String

    var translatedPTRAvailable: Bool { !translatedPTRBody.isEmpty }
}

enum NewsPTRCatalog {
    static let channelsPTRValue: [NewsPTRChannel] = {
        let slugsPTRValue: [(String, String)] = [
            ("al-jazeera-english", "半岛电视台英语频道"),
            ("associated-press", "美联社"),
            ("australian-financial-review", "澳大利亚金融评论"),
            ("blasting-news-br", "Blasting News (巴西)"),
            ("business-insider", "商业内幕"),
            ("business-insider-uk", "商业内幕 (英国)"),
            ("crypto-coins-news", "加密货币新闻"),
            ("der-tagesspiegel", "每日镜报"),
            ("entertainment-weekly", "娱乐周刊"),
            ("goteborgs-posten", "哥德堡邮报"),
            ("medical-news-today", "今日医学新闻"),
            ("national-geographic", "国家地理"),
            ("new-york-magazine", "纽约杂志"),
            ("svenska-dagbladet", "瑞典日报"),
            ("the-american-conservative", "美国保守派"),
            ("the-globe-and-mail", "环球邮报"),
            ("the-huffington-post", "赫芬顿邮报"),
            ("the-jerusalem-post", "耶路撒冷邮报"),
            ("the-times-of-india", "印度时报"),
            ("the-wall-street-journal", "华尔街日报"),
            ("the-washington-post", "华盛顿邮报"),
            ("the-washington-times", "华盛顿时报"),
            ("wirtschafts-woche", "经济周刊")
        ]
        let googleNewsPTRValue: [(String, String)] = [
            ("google-news-ar", "Google 新闻 (阿根廷)"),
            ("google-news-au", "Google 新闻 (澳大利亚)"),
            ("google-news-br", "Google 新闻 (巴西)"),
            ("google-news-ca", "Google 新闻 (加拿大)"),
            ("google-news-fr", "Google 新闻 (法国)"),
            ("google-news-in", "Google 新闻 (印度)"),
            ("google-news-il", "Google 新闻 (以色列)"),
            ("google-news-it", "Google 新闻 (意大利)"),
            ("google-news-ru", "Google 新闻 (俄罗斯)"),
            ("google-news-sa", "Google 新闻 (沙特阿拉伯)"),
            ("google-news-uk", "Google 新闻 (英国)")
        ]
        return slugsPTRValue.map { NewsPTRChannel(id: $0.0, namePTRValue: $0.1, isGoogleNewsPTRValue: false) }
            + googleNewsPTRValue.map { NewsPTRChannel(id: $0.0, namePTRValue: $0.1, isGoogleNewsPTRValue: true) }
    }()

    static let sampleArticlesPTRValue: [NewsPTRArticle] = {
        let formatterPTRValue = ISO8601DateFormatter()
        func datePTRValue(_ stringPTRValue: String) -> Date {
            formatterPTRValue.date(from: stringPTRValue) ?? Date()
        }
        return [
            NewsPTRArticle(
                id: "sample-ai-language",
                titlePTRValue: "人工智能正在改变我们学习语言的方式",
                summaryPTRValue: "从即时翻译到个性化练习，AI 工具让跨语言交流变得更简单。",
                sourcePTRValue: "科技观察",
                urlPTRValue: "",
                publishedPTRAt: datePTRValue("2026-12-08T09:00:00Z"),
                bodyPTRValue: "人工智能正在重新定义语言学习。过去，学习者需要依赖词典和课堂练习；如今，语音识别与生成式模型可以在对话中即时给出反馈。研究显示，短时、高频的练习比一次长时间学习更有效。专家建议把翻译工具当作理解的桥梁，而不是完全替代真实的语言交流。",
                translatedPTRTitle: "AI Is Changing the Way We Learn Languages",
                translatedPTRBody: "Artificial intelligence is redefining language learning. In the past, learners relied on dictionaries and classroom drills; today, speech recognition and generative models can give instant feedback during conversation. Research shows that short, frequent practice is more effective than a single long session. Experts suggest using translation tools as a bridge to understanding rather than a complete replacement for real communication.",
                channelPTRIDs: ["google-news-uk", "business-insider"],
                symbolPTRName: "brain.head.profile"
            ),
            NewsPTRArticle(
                id: "sample-travel",
                titlePTRValue: "冬季旅行：如何用一部手机应对语言障碍",
                summaryPTRValue: "离线翻译、拍照识别和语音对话，让旅途更从容。",
                sourcePTRValue: "旅行周刊",
                urlPTRValue: "",
                publishedPTRAt: datePTRValue("2026-12-07T11:30:00Z"),
                bodyPTRValue: "在陌生城市旅行时，语言往往是最先遇到的挑战。提前下载离线语言包、保存常用短语、使用拍照翻译识别菜单和路牌，都能显著减少沟通成本。遇到网络不稳定时，端上识别与词典仍然可以帮助你完成基本交流。",
                translatedPTRTitle: "Winter Travel: Handling Language Barriers with One Phone",
                translatedPTRBody: "When traveling in an unfamiliar city, language is often the first challenge. Downloading offline language packs in advance, saving common phrases, and using camera translation for menus and signs can significantly reduce communication costs. When the network is unstable, on-device recognition and dictionaries can still help you manage basic conversations.",
                channelPTRIDs: ["google-news-ca", "national-geographic"],
                symbolPTRName: "airplane"
            ),
            NewsPTRArticle(
                id: "sample-culture",
                titlePTRValue: "跨文化沟通中的礼貌表达",
                summaryPTRValue: "同一句话在不同文化中可能有完全不同的语气。",
                sourcePTRValue: "文化评论",
                urlPTRValue: "",
                publishedPTRAt: datePTRValue("2026-12-06T08:20:00Z"),
                bodyPTRValue: "跨文化沟通不仅是词汇的转换，更是语气的调整。在商务邮件中，直接表达观点在一种文化里可能被视为高效，在另一种文化里却可能显得生硬。了解对方的沟通习惯，并适当使用礼貌用语，有助于建立信任。",
                translatedPTRTitle: "Polite Expressions in Cross-Cultural Communication",
                translatedPTRBody: "Cross-cultural communication is not only about converting words but also about adjusting tone. In business emails, stating an opinion directly may be seen as efficient in one culture and blunt in another. Understanding the other party's communication habits and using polite expressions appropriately helps build trust.",
                channelPTRIDs: ["the-huffington-post", "google-news-fr"],
                symbolPTRName: "bubble.left.and.bubble.right"
            ),
            NewsPTRArticle(
                id: "sample-medical",
                titlePTRValue: "远程医疗如何帮助多语言患者",
                summaryPTRValue: "实时翻译正在成为问诊过程中的重要辅助工具。",
                sourcePTRValue: "健康时报",
                urlPTRValue: "",
                publishedPTRAt: datePTRValue("2026-12-05T14:10:00Z"),
                bodyPTRValue: "在医疗场景中，准确理解症状描述至关重要。多家医院正在试点实时语音翻译，让医生与多语言患者更顺畅地交流。专家提醒，翻译工具应作为辅助，涉及剂量、过敏史等关键信息时仍需人工确认。",
                translatedPTRTitle: "How Telemedicine Helps Multilingual Patients",
                translatedPTRBody: "In medical settings, accurately understanding symptom descriptions is crucial. Several hospitals are piloting real-time voice translation so doctors and multilingual patients can communicate more smoothly. Experts caution that translation tools should be aids; critical information such as dosages and allergy history still requires human confirmation.",
                channelPTRIDs: ["medical-news-today", "google-news-au"],
                symbolPTRName: "cross.case"
            ),
            NewsPTRArticle(
                id: "sample-business",
                titlePTRValue: "全球团队的会议翻译需求上升",
                summaryPTRValue: "企业正在寻找更可靠的实时字幕与会议记录方案。",
                sourcePTRValue: "商业前沿",
                urlPTRValue: "",
                publishedPTRAt: datePTRValue("2026-12-04T16:00:00Z"),
                bodyPTRValue: "随着远程办公普及，跨时区、跨语言的会议成为常态。企业开始采用实时字幕、自动纪要和语音翻译来降低沟通成本。分析人士指出，准确率与隐私保护将是企业选择工具时最重要的两个因素。",
                translatedPTRTitle: "Rising Demand for Meeting Translation in Global Teams",
                translatedPTRBody: "With remote work becoming common, cross-time-zone and cross-language meetings are the norm. Companies are adopting real-time captions, automatic summaries and voice translation to reduce communication costs. Analysts note that accuracy and privacy protection will be the two most important factors when companies choose tools.",
                channelPTRIDs: ["business-insider", "the-wall-street-journal"],
                symbolPTRName: "briefcase"
            ),
            NewsPTRArticle(
                id: "sample-environment",
                titlePTRValue: "气候报道需要更清晰的语言",
                summaryPTRValue: "科学传播者尝试用更简单的表达解释复杂议题。",
                sourcePTRValue: "环境观察",
                urlPTRValue: "",
                publishedPTRAt: datePTRValue("2026-12-03T07:45:00Z"),
                bodyPTRValue: "气候科学涉及大量专业术语，普通读者往往难以理解。传播者正在尝试使用比喻、图表和更短句子来解释关键概念。研究显示，清晰的语言能提高公众对科学结论的信任度。",
                translatedPTRTitle: "Climate Reporting Needs Clearer Language",
                translatedPTRBody: "Climate science involves a large number of technical terms that ordinary readers often find difficult to understand. Communicators are trying to use metaphors, charts and shorter sentences to explain key concepts. Research shows that clear language can increase public trust in scientific conclusions.",
                channelPTRIDs: ["national-geographic", "der-tagesspiegel"],
                symbolPTRName: "leaf"
            ),
            NewsPTRArticle(
                id: "sample-sports",
                titlePTRValue: "国际赛事中的多语言解说",
                summaryPTRValue: "实时字幕让更多观众跟上比赛节奏。",
                sourcePTRValue: "体育世界",
                urlPTRValue: "",
                publishedPTRAt: datePTRValue("2026-12-02T12:30:00Z"),
                bodyPTRValue: "大型国际赛事正在测试多语言实时解说与字幕服务。观众可以选择自己熟悉的语言观看比赛，同时获得技术统计和战术解读。组织者表示，这项服务将在下一赛季扩大覆盖范围。",
                translatedPTRTitle: "Multilingual Commentary at International Events",
                translatedPTRBody: "Major international events are testing multilingual real-time commentary and captions. Audiences can watch in a language they know while receiving statistics and tactical analysis. Organizers say the service will expand next season.",
                channelPTRIDs: ["google-news-br", "al-jazeera-english"],
                symbolPTRName: "sportscourt"
            ),
            NewsPTRArticle(
                id: "sample-education",
                titlePTRValue: "课堂里的翻译工具应该怎么用",
                summaryPTRValue: "教师更关注工具是否真正促进了理解。",
                sourcePTRValue: "教育观察",
                urlPTRValue: "",
                publishedPTRAt: datePTRValue("2026-12-01T10:05:00Z"),
                bodyPTRValue: "越来越多的课堂开始允许学生使用翻译工具。支持者认为，这能帮助初学阶段的学生更快理解内容；反对者则担心学生依赖工具而忽略语言学习本身。教育研究者建议，教师应明确使用场景，并通过口语练习巩固学习成果。",
                translatedPTRTitle: "How Should Translation Tools Be Used in Classrooms?",
                translatedPTRBody: "More classrooms are allowing students to use translation tools. Supporters argue that this helps beginners understand content faster; critics worry that students will rely on tools and neglect language learning itself. Education researchers suggest that teachers should define scenarios clearly and reinforce learning through speaking practice.",
                channelPTRIDs: ["google-news-in", "the-times-of-india"],
                symbolPTRName: "graduationcap"
            )
        ]
    }()
}
