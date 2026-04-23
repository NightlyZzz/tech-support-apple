import Foundation

struct TicketDetailsRealtimePayloadDecoder {
    private let jsonDecoder: JSONDecoder

    init() {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        self.jsonDecoder = decoder
    }

    func decodeLog(from payload: String) -> AppTicketLog? {
        guard let payloadData = payload.data(using: .utf8) else {
            return nil
        }

        return try? jsonDecoder.decode(AppTicketLog.self, from: payloadData)
    }

    func decodeTicket(from payload: String) -> AppTicket? {
        guard let payloadData = payload.data(using: .utf8) else {
            return nil
        }

        return try? jsonDecoder.decode(AppTicket.self, from: payloadData)
    }
}
