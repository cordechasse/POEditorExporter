//
//  ExportProjectType.swift
//
//
//  Created by Nicolas Bush on 21/02/2023.
//

import Foundation

enum ExportProjectType: String {
    case arb // [Flutter ARB],
    case csv // [CSV],
    case ini // [INI],
    case keyValueJson = "key_value_json" // [Key-Value JSON],
    case json // [JSON],
    case po // [Gettext PO],
    case pot // [Gettext POT],
    case mo // [Gettext MO],
    case properties // [Java Properties],
    case resw // [.NET RESW], resx [.NET RESX],
    case ts // [Qt TS],
    case appleStrings = "apple_strings" // [iOS Strings],
    case xliff // [iOS XLIFF],
    case xliff_1_2 // [XLIFF 1.2],
    case xlf // [Angular XLIFF],
    case xmb // [Angular XMB],
    case xtb // [Angular XTB],
    case rise360Xliff = "rise_360_xliff" // [Rise 360 XLIFF],
    case xls // [Microsoft Excel],
    case xlsx // [Microsoft Excel],
    case androidStrings = "android_strings" // [Android String Resources],
    case yml // [YAML]
}
