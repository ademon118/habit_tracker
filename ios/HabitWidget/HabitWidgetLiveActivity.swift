//
//  HabitWidgetLiveActivity.swift
//  HabitWidget
//
//  Created by AUNGKOKONAING on 18/02/2026.
//

import ActivityKit
import WidgetKit
import SwiftUI

@available(iOS 16.1, *)
struct HabitWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

@available(iOS 16.1, *)
struct HabitWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: HabitWidgetAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension HabitWidgetAttributes {
    fileprivate static var preview: HabitWidgetAttributes {
        HabitWidgetAttributes(name: "World")
    }
}

extension HabitWidgetAttributes.ContentState {
    fileprivate static var smiley: HabitWidgetAttributes.ContentState {
        HabitWidgetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: HabitWidgetAttributes.ContentState {
         HabitWidgetAttributes.ContentState(emoji: "🤩")
     }
}


