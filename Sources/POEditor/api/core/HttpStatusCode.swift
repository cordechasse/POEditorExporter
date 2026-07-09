//
// Created by Nicolas Bush on 2019-05-17.
// Copyright (c) 2019 Nicolas Bush. All rights reserved.
//

import Foundation

enum HTTPStatusCode {
    // 1×× Informational
    case continu
    case switchingProtocols
    case processing

    // 2×× Success
    case ok
    case created
    case accepted
    case nonAuthoritativeInformation
    case noContent
    case resetContent
    case partialContent
    case multiStatus
    case alreadyReported
    case imUsed

    // 3×× Redirection
    case multipleChoices
    case movedPermanently
    case found
    case seeOther
    case notModified
    case useProxy
    case temporaryRedirect
    case permanentRedirect

    // 4×× Client Error
    case badRequest
    case unauthorized
    case paymentRequired
    case forbidden
    case notFound
    case methodNotAllowed
    case notAcceptable
    case proxyAuthenticationRequired
    case requestTimeout
    case conflict
    case gone
    case lengthRequired
    case preconditionFailed
    case payloadTooLarge
    case requestURITooLong
    case unsupportedMediaType
    case requestedRangeNotSatisfiable
    case expectationFailed
    case iMATeapot
    case misdirectedRequest
    case unprocessableEntity
    case locked
    case failedDependency
    case upgradeRequired
    case preconditionRequired
    case tooManyRequests
    case requestHeaderFieldsTooLarge
    case connectionClosedWithoutResponse
    case unavailableForLegalReasons
    case clientClosedRequest

    // 5×× Server Error
    case internalServerError
    case notImplemented
    case badGateway
    case serviceUnavailable
    case gatewayTimeout
    case httpVersionNotSupported
    case variantAlsoNegotiates
    case insufficientStorage
    case loopDetected
    case notExtended
    case networkAuthenticationRequired
    case networkConnectTimeoutError

    case clientDataUpgrade

    /// custom
    case custom(code: Int)
}

extension HTTPStatusCode: RawRepresentable {
    init?(rawValue: Int) {
        switch rawValue {
            // 1×× Informational
            case 100: self = .continu
            case 101: self = .switchingProtocols
            case 102: self = .processing
            // 2×× Success
            case 200: self = .ok
            case 201: self = .created
            case 202: self = .accepted
            case 203: self = .nonAuthoritativeInformation
            case 204: self = .noContent
            case 205: self = .resetContent
            case 206: self = .partialContent
            case 207: self = .multiStatus
            case 208: self = .alreadyReported
            case 226: self = .imUsed
            // 3×× Redirection
            case 300: self = .multipleChoices
            case 301: self = .movedPermanently
            case 302: self = .found
            case 303: self = .seeOther
            case 304: self = .notModified
            case 305: self = .useProxy
            case 307: self = .temporaryRedirect
            case 308: self = .permanentRedirect
            // 4×× Client Error
            case 400: self = .badRequest
            case 401: self = .unauthorized
            case 402: self = .paymentRequired
            case 403: self = .forbidden
            case 404: self = .notFound
            case 405: self = .methodNotAllowed
            case 406: self = .notAcceptable
            case 407: self = .proxyAuthenticationRequired
            case 408: self = .requestTimeout
            case 409: self = .conflict
            case 410: self = .gone
            case 411: self = .lengthRequired
            case 412: self = .preconditionFailed
            case 413: self = .payloadTooLarge
            case 414: self = .requestURITooLong
            case 415: self = .unsupportedMediaType
            case 416: self = .requestedRangeNotSatisfiable
            case 417: self = .expectationFailed
            case 418: self = .iMATeapot
            case 421: self = .misdirectedRequest
            case 422: self = .unprocessableEntity
            case 423: self = .locked
            case 424: self = .failedDependency
            case 426: self = .upgradeRequired
            case 428: self = .preconditionRequired
            case 429: self = .tooManyRequests
            case 431: self = .requestHeaderFieldsTooLarge
            case 444: self = .connectionClosedWithoutResponse
            case 451: self = .unavailableForLegalReasons
            case 499: self = .clientClosedRequest
            // 5×× Server Error
            case 500: self = .internalServerError
            case 501: self = .notImplemented
            case 502: self = .badGateway
            case 503: self = .serviceUnavailable
            case 504: self = .gatewayTimeout
            case 505: self = .httpVersionNotSupported
            case 506: self = .variantAlsoNegotiates
            case 507: self = .insufficientStorage
            case 508: self = .loopDetected
            case 510: self = .notExtended
            case 511: self = .networkAuthenticationRequired
            case 599: self = .networkConnectTimeoutError
            case 530: self = .clientDataUpgrade
            default:
                self = .custom(code: rawValue)
        }
    }

    var rawValue: Int {
        switch self {
            // 1×× Informational
            case .continu: 100
            case .switchingProtocols: 101
            case .processing: 102
            // 2×× Success
            case .ok: 200
            case .created: 201
            case .accepted: 202
            case .nonAuthoritativeInformation: 203
            case .noContent: 204
            case .resetContent: 205
            case .partialContent: 206
            case .multiStatus: 207
            case .alreadyReported: 208
            case .imUsed: 226
            // 3×× Redirection
            case .multipleChoices: 300
            case .movedPermanently: 301
            case .found: 302
            case .seeOther: 303
            case .notModified: 304
            case .useProxy: 305
            case .temporaryRedirect: 307
            case .permanentRedirect: 308
            // 4×× Client Error
            case .badRequest: 400
            case .unauthorized: 401
            case .paymentRequired: 402
            case .forbidden: 403
            case .notFound: 404
            case .methodNotAllowed: 405
            case .notAcceptable: 406
            case .proxyAuthenticationRequired: 407
            case .requestTimeout: 408
            case .conflict: 409
            case .gone: 410
            case .lengthRequired: 411
            case .preconditionFailed: 412
            case .payloadTooLarge: 413
            case .requestURITooLong: 414
            case .unsupportedMediaType: 415
            case .requestedRangeNotSatisfiable: 416
            case .expectationFailed: 417
            case .iMATeapot: 418
            case .misdirectedRequest: 421
            case .unprocessableEntity: 422
            case .locked: 423
            case .failedDependency: 424
            case .upgradeRequired: 426
            case .preconditionRequired: 428
            case .tooManyRequests: 429
            case .requestHeaderFieldsTooLarge: 431
            case .connectionClosedWithoutResponse: 444
            case .unavailableForLegalReasons: 451
            case .clientClosedRequest: 499
            // 5×× Server Error
            case .internalServerError: 500
            case .notImplemented: 501
            case .badGateway: 502
            case .serviceUnavailable: 503
            case .gatewayTimeout: 504
            case .httpVersionNotSupported: 505
            case .variantAlsoNegotiates: 506
            case .insufficientStorage: 507
            case .loopDetected: 508
            case .notExtended: 510
            case .networkAuthenticationRequired: 511
            case .networkConnectTimeoutError: 599
            case .clientDataUpgrade: 530
            case let .custom(code):
                code
        }
    }
}
