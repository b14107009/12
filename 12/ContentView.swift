//
//  ContentView.swift
//  12
//
//  Created by 李玥霖 on 2025/11/23.
//

import SwiftUI

extension Color {
    static let LightBlue = Color(red: 0.80, green: 0.90, blue: 1.00)
    static let MediumBlue = Color(red: 0.55, green: 0.75, blue: 0.95)
    static let DarkBlue = Color(red: 0.20, green: 0.45, blue: 0.75)
}

struct DiscountCalculatorView: View {

    @State private var priceText: String = ""
    @State private var quantity: Int = 1
    @State private var discount: Int = 100
    @State private var specialDiscount: SpecialDiscount = .none

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    .LightBlue.opacity(0.9),
                    .MediumBlue.opacity(0.55),
                    .DarkBlue.opacity(0.35)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 30) {

                    //金額輸入
                    GlassCard {
                        VStack(spacing: 16) {
                            GlassTitle("商品金額")

                            TextField("輸入商品金額", text: $priceText)
                                .keyboardType(.decimalPad)
                                .padding()
                                .background(.ultraThinMaterial)
                                .cornerRadius(12)
                                .foregroundColor(.black)
                        }
                    }

                    //件數選擇
                    GlassCard {
                        VStack(spacing: 12) {
                            GlassTitle("選擇件數")

                            HStack {
                                ForEach(1..<6) { num in
                                    GlassButton(title: "\(num) 件",
                                                isSelected: quantity == num) {
                                        quantity = num
                                    }
                                }
                            }
                        }
                    }

                    //第二件優惠
                    GlassCard {
                        VStack(spacing: 12) {
                            GlassTitle("第二件特殊優惠")

                            VStack(spacing: 10) {
                                ForEach(SpecialDiscount.allCases, id: \.self) { sd in
                                    GlassButton(title: sd.title,
                                                isSelected: specialDiscount == sd) {
                                        specialDiscount = sd
                                    }
                                }
                            }
                        }
                    }

                    //一般折扣
                    if specialDiscount == .none {
                        GlassCard {
                            VStack(spacing: 12) {
                                GlassTitle("一般折扣")

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack {
                                        let discounts = [100, 95, 90, 85, 80, 75, 70, 65, 60]

                                        ForEach(discounts, id: \.self) { d in
                                            GlassButton(title: "\(d) 折",
                                                        isSelected: discount == d) {
                                                discount = d
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    //結果
                    GlassCard {
                        VStack(spacing: 16) {
                            GlassTitle("計算結果", isLarge: true)

                            GlassInfo("總金額：\(totalPrice, default: "%.0f") 元")
                            GlassSubInfo("平均每件：\(averagePrice, default: "%.0f") 元")
                        }
                    }

                }
                .padding(.top, 40)
                .padding(.horizontal)
                .padding(.bottom, 80)
            }
        }
    }


    // 計算
    var totalPrice: Double {
        let price = Double(priceText) ?? 0
        switch specialDiscount {
        case .half:  return calcSpecial(price: price, rate: 0.5)
        case .sixty: return calcSpecial(price: price, rate: 0.6)
        case .free:  return calcSpecial(price: price, rate: 0.0)
        case .none:
            return price * Double(discount) / 100 * Double(quantity)
        }
    }

    func calcSpecial(price: Double, rate: Double) -> Double {
        var total: Double = 0
        for i in 1...quantity {
            total += (i % 2 == 0) ? price * rate : price
        }
        return total
    }

    var averagePrice: Double {
        quantity == 0 ? 0 : totalPrice / Double(quantity)
    }
}


//第二件優惠選單
enum SpecialDiscount: CaseIterable {
    case none, half, sixty, free

    var title: String {
        switch self {
        case .none: return "無"
        case .half: return "第二件半價"
        case .sixty: return "第二件六折"
        case .free: return "第二件免費"
        }
    }
}


struct GlassCard<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }

    var body: some View {
        VStack { content }
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(.ultraThinMaterial)
            .cornerRadius(25)
            .shadow(color: .DarkBlue.opacity(0.22), radius: 16, x: 0, y: 6)
            .overlay(
                RoundedRectangle(cornerRadius: 25)
                    .stroke(Color.white.opacity(0.25), lineWidth: 1)
            )
    }
}


struct GlassButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .padding(.vertical, 10)
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity)
                .background(.ultraThinMaterial)
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(isSelected ? Color.DarkBlue.opacity(0.95)
                                           : Color.DarkBlue.opacity(0.35),
                                lineWidth: 1.6)
                )
                .shadow(color: Color.DarkBlue.opacity(isSelected ? 0.45 : 0.15),
                        radius: 10, y: 4)
                .foregroundColor(.DarkBlue)
                .scaleEffect(isSelected ? 1.06 : 1.0)
                .animation(.spring(response: 0.28, dampingFraction: 0.7),
                           value: isSelected)
        }
    }
}

func GlassTitle(_ text: String, isLarge: Bool = false) -> some View {
    Text(text)
        .font(isLarge ? .title2.bold() : .headline)
        .foregroundColor(.DarkBlue)
        .shadow(color: .DarkBlue.opacity(0.5), radius: 2)
}

func GlassInfo(_ text: String) -> some View {
    Text(text)
        .font(.title3)
        .foregroundColor(.DarkBlue)
        .shadow(color: .DarkBlue.opacity(0.5), radius: 1)
}

func GlassSubInfo(_ text: String) -> some View {
    Text(text)
        .font(.title3)
        .foregroundColor(.DarkBlue.opacity(0.9))
        .shadow(color: .DarkBlue.opacity(0.4), radius: 1)
}


#Preview {
    DiscountCalculatorView()
}

