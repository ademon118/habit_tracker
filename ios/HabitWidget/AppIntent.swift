//
//  AppIntent.swift
//  HabitWidget
//
//  Created by AUNGKOKONAING on 18/02/2026.
//

import WidgetKit
import AppIntents

// Configuration intent from the Xcode template is not used by the current
// widget (we use `StaticConfiguration`). Keeping it active can trigger
// AppIntents availability issues on iOS 16.1+ in extensions, so it is
// commented out. Re‑enable and adjust if you later adopt AppIntentConfiguration.
//
// @available(iOSApplicationExtension 17.0, *)
// struct ConfigurationAppIntent: WidgetConfigurationIntent {
//     static var title: LocalizedStringResource { "Configuration" }
//     static var description: IntentDescription { "This is an example widget." }
//
//     // An example configurable parameter.
//     @Parameter(title: "Favorite Emoji", default: "😃")
//     var favoriteEmoji: String
// }
