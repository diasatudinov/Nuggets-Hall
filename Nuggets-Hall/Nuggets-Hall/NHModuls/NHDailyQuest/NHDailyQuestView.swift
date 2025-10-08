//
//  NHDailyQuestView.swift
//  Nuggets-Hall
//
//

import SwiftUI

struct NHDailyQuestView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var isReceived = false
    var body: some View {
        ZStack {
            
            VStack {
                
                ZStack {
                    
                    Image(.dailyBgNH)
                        .resizable()
                        .scaledToFit()
                    
                    VStack {
                        Spacer()
                        
                        Button {
                            isReceived.toggle()
                        } label: {
                            Image(isReceived ? .receivedBtnNH : .claimBtnNH)
                                .resizable()
                                .scaledToFit()
                                .frame(height: ZZDeviceManager.shared.deviceType == .pad ? 88:65)
                        }
                        
                    }.padding(.bottom, 40)
                    
                }.frame(height: ZZDeviceManager.shared.deviceType == .pad ? 88:320)
                
            }
            
            VStack {
                HStack {
                    Button {
                        presentationMode.wrappedValue.dismiss()
                        
                    } label: {
                        Image(.backIconNH)
                            .resizable()
                            .scaledToFit()
                            .frame(height: ZZDeviceManager.shared.deviceType == .pad ? 100:60)
                    }
                    
                    Spacer()
                    
                    ZZCoinBg()
                    
                }.padding()
                Spacer()
                
            }
        }.frame(maxWidth: .infinity)
            .background(
                ZStack {
                    Image(.menuBgNH)
                        .resizable()
                        .ignoresSafeArea()
                        .scaledToFill()
                }
            )
    }
}

#Preview {
    NHDailyQuestView()
}
