//
//  Believe_App.swift
//  Believe.
//
//  Created by 泉七海 on 2024/03/30.
//

import SwiftUI
import GoogleMobileAds
import UserNotifications

class AppDelegate: UIResponder, UIApplicationDelegate {
    
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        // Google Mobile Ads の初期化
        GADMobileAds.sharedInstance().start(completionHandler: nil)
        
        // ローカル通知の許可リクエスト
        requestNotificationPermission()
        
        return true
    }
    
    // 通知の許可をリクエスト
    func requestNotificationPermission() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("通知の許可エラー: \(error.localizedDescription)")
            } else if granted {
                print("通知が許可されました")
            } else {
                print("通知が拒否されました")
            }
        }
    }
}

@main
struct Be_lieve_App: App {
    
    // AppDelegate の使用
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    init() {
        // 1週間分のランダムな通知をセット（エラーを防ぐため関数を追加）
        scheduleWeeklyRandomNotifications()
    }
    
    var body: some Scene {
        WindowGroup {
            CameraView()
        }
    }
    
    // 毎日 10:00 〜 22:00 の間でランダムな時間に通知をスケジュール（7日分）
    func scheduleWeeklyRandomNotifications() {
        let center = UNUserNotificationCenter.current()
        
        // 既存の通知を削除（重複防止）
        center.removeAllPendingNotificationRequests()
        
        let messages = [
            "今日も信じよう🕊️",
            "自分を信じる力が未来を作る🕊️",
            "あなたの信念を大切に🕊️",
            "最高の一日になりますように🕊️",
            "Believe in yourself🕊️",
            "あなたならできる🕊️",
            "夢に向かって一歩ずつ🕊️",
            "新しい可能性を信じて🕊️",
            "奇跡は信じる人のもとへ🕊️",
            "どんな日もあなたの味方🕊️",
            "一歩踏み出す勇気を🕊️",
            "今日の挑戦が未来を作る🕊️",
            "あなたの努力は報われる🕊️",
            "幸せは信じる心から🕊️",
            "人生はあなたの手の中に🕊️",
            "光は必ず見つかる🕊️",
            "諦めなければ道は開ける🕊️",
            "可能性は無限大🕊️",
            "今日のあなたも素晴らしい🕊️",
            "心の声を信じて🕊️",
            "すべての瞬間に意味がある🕊️",
            "焦らずゆっくり、自分らしく🕊️",
            "どんな日も大切な一日🕊️",
            "希望を持ち続けよう🕊️",
            "君の頑張りは誰かの希望🕊️",
            "変化を恐れず前へ🕊️",
            "一歩ずつ成長していこう🕊️",
            "笑顔が未来を照らす🕊️",
            "目標を信じて突き進もう🕊️",
            "心からの願いは叶う🕊️",
            "今この瞬間を大切に🕊️",
            "あなたの可能性を広げよう🕊️",
            "明日はもっと素晴らしい🕊️",
            "奇跡は日々の中にある🕊️",
            "たとえ小さな一歩でも🕊️",
            "信じることで道が開ける🕊️",
            "どんな夢も叶えられる🕊️",
            "あなたの強さを信じて🕊️",
            "今できることから始めよう🕊️",
            "可能性に限界はない🕊️",
            "いつかの未来が今を作る🕊️",
            "幸せはすぐそばに🕊️",
            "君の心の中に答えがある🕊️",
            "心が動くことを大切に🕊️",
            "あなたの存在が素晴らしい🕊️",
            "努力の先には光がある🕊️",
            "未来を信じる力が大切🕊️",
            "夢は大きく、心は広く🕊️",
            "前向きな心が成功を引き寄せる🕊️",
            "今日の決断が未来を変える🕊️",
            "どんな時も自分を信じて🕊️",
            "可能性を信じて飛び立とう🕊️"
        ]
        
        let calendar = Calendar.current
        
        for dayOffset in 0..<7 { // 7日分の通知をセット
            let content = UNMutableNotificationContent()
            content.title = "Let's Believe!"
            content.body = messages.randomElement() ?? "今日も信じよう🕊️"
            content.sound = .default

            // 10:00 〜 22:00 の間でランダムな時間を生成
            let randomHour = Int.random(in: 10...22)
            let randomMinute = Int.random(in: 0...59)

            // 通知日付を設定（今日 + dayOffset）
            var dateComponents = calendar.dateComponents([.year, .month, .day], from: Date())
            dateComponents.day! += dayOffset
            dateComponents.hour = randomHour
            dateComponents.minute = randomMinute
            
            //let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 10, repeats: false) //動作確認用
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
            let request = UNNotificationRequest(identifier: "random_notification_\(dayOffset)", content: content, trigger: trigger)

            center.add(request) { error in
                if let error = error {
                    print("通知のスケジュールエラー: \(error.localizedDescription)")
                } else {
                    print("\(dateComponents.year!)-\(dateComponents.month!)-\(dateComponents.day!) ランダムな時間（\(randomHour):\(String(format: "%02d", randomMinute))）に通知がスケジュールされました")
                }
            }
        }
    }
}
