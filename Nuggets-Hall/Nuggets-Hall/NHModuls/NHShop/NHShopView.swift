//
//  NHShopView.swift
//  Nuggets-Hall
//
//

import SwiftUI

struct NHShopView: View {
    @StateObject var user = ZZUser.shared
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var viewModel: CPShopViewModel
    @State var category: JGItemCategory?
    var body: some View {
        ZStack {
            
            if let category = category {
                VStack {
                    
                    Image(category == .skin ? .skinsHeadWH : .bgHeadWH)
                        .resizable()
                        .scaledToFit()
                        .frame(height: ZZDeviceManager.shared.deviceType == .pad ? 100:75)
                    HStack {
                        
                        ForEach(category == .skin ? viewModel.shopSkinItems :viewModel.shopBgItems, id: \.self) { item in
                            achievementItem(item: item, category: category == .skin ? .skin : .background)
                            
                        }
                        
                        
                    }
                }
            } else {
                VStack(spacing: 35) {
                    Image(.shopTextWH)
                        .resizable()
                        .scaledToFit()
                        .frame(height: ZZDeviceManager.shared.deviceType == .pad ? 100:70)
                    
                    VStack(spacing: 30) {
                        Button {
                            category = .skin
                        } label: {
                            Image(.skinsTextWH)
                                .resizable()
                                .scaledToFit()
                                .frame(height: ZZDeviceManager.shared.deviceType == .pad ? 100:75)
                        }
                        
                        Button {
                            category = .background
                        } label: {
                            Image(.bgTextWH)
                                .resizable()
                                .scaledToFit()
                                .frame(height: ZZDeviceManager.shared.deviceType == .pad ? 100:75)
                        }
                    }.frame(maxHeight: .infinity)
                }.padding()
            }
            
            
            
            VStack {
                HStack {
                    Button {
                        if category == nil {
                            presentationMode.wrappedValue.dismiss()
                        } else {
                            category = nil
                        }
                        
                    } label: {
                        Image(.backIconNH)
                            .resizable()
                            .scaledToFit()
                            .frame(height: ZZDeviceManager.shared.deviceType == .pad ? 100:50)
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
                        .scaledToFill()
                        .ignoresSafeArea()
                }
            )
    }
    
    @ViewBuilder func achievementItem(item: JGItem, category: JGItemCategory) -> some View {
        ZStack {
            
            Image(item.icon)
                .resizable()
                .scaledToFit()
            VStack {
                Spacer()
                Button {
                    viewModel.selectOrBuy(item, user: user, category: category)
                } label: {
                    
                    if viewModel.isPurchased(item, category: category) {
                        ZStack {
                            Image(viewModel.isCurrentItem(item: item, category: category) ? .usedBtnBgWH : .useBtnBgWH)
                                .resizable()
                                .scaledToFit()
                            
                        }.frame(height: ZZDeviceManager.shared.deviceType == .pad ? 50:42)
                        
                    } else {
                        Image(viewModel.isMoneyEnough(item: item, user: user, category: category) ? .hundredCoinWH : .hundredOffCoinWH)
                            .resizable()
                            .scaledToFit()
                            .frame(height: ZZDeviceManager.shared.deviceType == .pad ? 50:42)
                    }
                    
                    
                }
            }.offset(y: 8)
            
        }.frame(height: ZZDeviceManager.shared.deviceType == .pad ? 300:220)
        
    }
}

#Preview {
    NHShopView(viewModel: CPShopViewModel())
}
