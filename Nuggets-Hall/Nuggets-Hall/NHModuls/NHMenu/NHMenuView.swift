//
//  NHMenuView.swift
//  Nuggets-Hall
//
//

import SwiftUI

struct NHMenuView: View {
    @State private var showGame = false
    @State private var showShop = false
    @State private var showAchievement = false
    @State private var showMiniGames = false
    @State private var showSettings = false
    @State private var showCalendar = false
    @State private var showDailyReward = false
    
    //    @StateObject var shopVM = CPShopViewModel()
    
    var body: some View {
        
        ZStack {
            
            
            VStack(spacing: 0) {
                
                HStack {
                    Image(.loaderViewLogoNH)
                        .resizable()
                        .scaledToFit()
                        .frame(height: ZZDeviceManager.shared.deviceType == .pad ? 140:100)
                        .cornerRadius(12)
                    Spacer()
                    
                    ZZCoinBg()
                    
                    
                }.padding(20).padding(.bottom, 5)
                
                HStack(spacing: 20) {
                    VStack(spacing: 20) {
                        Button {
                            showShop = true
                        } label: {
                            Image(.shopIconNH)
                                .resizable()
                                .scaledToFit()
                                .frame(height: ZZDeviceManager.shared.deviceType == .pad ? 140:80)
                        }
                        
                        Button {
                            showAchievement = true
                        } label: {
                            Image(.achievementsIconNH)
                                .resizable()
                                .scaledToFit()
                                .frame(height: ZZDeviceManager.shared.deviceType == .pad ? 140:80)
                        }
                    }
                    
                    Button {
                        showGame = true
                    } label: {
                        Image(.playIconNH)
                            .resizable()
                            .scaledToFit()
                            .frame(height: ZZDeviceManager.shared.deviceType == .pad ? 140:125)
                    }
                    
                    VStack(spacing: 20) {
                        Button {
                            showDailyReward = true
                        } label: {
                            Image(.dailyIconNH)
                                .resizable()
                                .scaledToFit()
                                .frame(height: ZZDeviceManager.shared.deviceType == .pad ? 100:80)
                        }
                        
                        Button {
                            showSettings = true
                        } label: {
                            Image(.settingsIconNH)
                                .resizable()
                                .scaledToFit()
                                .frame(height: ZZDeviceManager.shared.deviceType == .pad ? 100:80)
                        }
                    }
                }
                Spacer()
            }
            
            
            
        }.frame(maxWidth: .infinity)
            .background(
                ZStack {
                    Image(.menuBgNH)
                        .resizable()
                        .edgesIgnoringSafeArea(.all)
                        .scaledToFill()
                }
            )
            .fullScreenCover(isPresented: $showGame) {
                //                YChooseLevel()
            }
            .fullScreenCover(isPresented: $showAchievement) {
                NHAchievementsView()
            }
            .fullScreenCover(isPresented: $showShop) {
//                                YShopView(viewModel: shopVM)
            }
            .fullScreenCover(isPresented: $showSettings) {
                NHSettingsView()
            }
            .fullScreenCover(isPresented: $showDailyReward) {
                NHDailyQuestView()
            }
    }
}
#Preview {
    NHMenuView()
}
