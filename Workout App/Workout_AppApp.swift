//
//  Workout_AppApp.swift
//  Workout App
//
//  Created by Thomaz Rassier on 2024-07-16.
//

import SwiftUI
import Firebase

@main
struct YourAppName: App {
    
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        WindowGroup {
            
            RootView()
            
            //MainAppView()
        }
    }
}

class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    FirebaseApp.configure()

    return true
  }
}
