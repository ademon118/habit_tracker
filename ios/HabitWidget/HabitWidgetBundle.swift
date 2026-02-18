//
//  HabitWidgetBundle.swift
//  HabitWidget
//
//  Created by AUNGKOKONAING on 18/02/2026.
//

import WidgetKit
import SwiftUI

@main
struct HabitWidgetBundle: WidgetBundle {
    var body: some Widget {
        HabitWidget()
        if #available(iOS 18.0, *) {
            HabitWidgetControl()
        }
        if #available(iOS 16.1, *) {
            HabitWidgetLiveActivity()
        }
    }
}
