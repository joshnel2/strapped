import SwiftUI

struct EarningsView: View {
    @StateObject private var earningsVM = EarningsViewModel()
    @State private var selectedPeriod: TimePeriod = .week
    @State private var showCashOut = false

    enum TimePeriod: String, CaseIterable {
        case day = "Today"
        case week = "This Week"
        case month = "This Month"
        case all = "All Time"
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.strappedBlack.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: StrappedSpacing.lg) {
                        // Balance card
                        VStack(spacing: StrappedSpacing.md) {
                            Text("Available Balance")
                                .font(StrappedFont.subheadline)
                                .foregroundColor(.strappedGray)

                            Text("$\(String(format: "%.2f", earningsVM.availableBalance))")
                                .font(StrappedFont.bold(48))
                                .foregroundColor(.strappedGreen)

                            HStack(spacing: StrappedSpacing.md) {
                                StrappedButton(title: "Cash Out", icon: "arrow.up.circle", style: .primary) {
                                    showCashOut = true
                                }

                                StrappedButton(title: "History", icon: "clock", style: .outline) {
                                    // Show history
                                }
                            }
                        }
                        .padding(StrappedSpacing.xl)
                        .background(
                            LinearGradient(
                                colors: [Color.strappedGreen.opacity(0.1), Color.strappedBlack],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(StrappedRadius.xl)
                        .padding(.horizontal, StrappedSpacing.md)

                        // Period selector
                        HStack(spacing: 0) {
                            ForEach(TimePeriod.allCases, id: \.self) { period in
                                Button(action: { withAnimation { selectedPeriod = period } }) {
                                    Text(period.rawValue)
                                        .font(StrappedFont.footnote)
                                        .foregroundColor(selectedPeriod == period ? .strappedBlack : .strappedGray)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, StrappedSpacing.sm)
                                        .background(selectedPeriod == period ? Color.strappedGreen : Color.clear)
                                        .cornerRadius(StrappedRadius.sm)
                                }
                            }
                        }
                        .padding(4)
                        .background(Color.strappedDarkGray)
                        .cornerRadius(StrappedRadius.md)
                        .padding(.horizontal, StrappedSpacing.md)

                        // Stats grid
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: StrappedSpacing.md) {
                            StatCard(title: "Total Earned", value: "$\(String(format: "%.2f", earningsVM.totalEarnings))", icon: "dollarsign.circle.fill")
                            StatCard(title: "Recordings", value: "\(earningsVM.totalRecordings)", icon: "video.fill", color: .strappedBlue)
                            StatCard(title: "Avg per Job", value: "$\(String(format: "%.2f", earningsVM.avgPerJob))", icon: "chart.bar.fill", color: .strappedYellow)
                            StatCard(title: "Rating", value: String(format: "%.1f", earningsVM.rating), icon: "star.fill", color: .strappedYellow)
                        }
                        .padding(.horizontal, StrappedSpacing.md)

                        // Earnings chart placeholder
                        VStack(alignment: .leading, spacing: StrappedSpacing.sm) {
                            Text("Earnings Overview")
                                .font(StrappedFont.headline)
                                .foregroundColor(.strappedWhite)

                            // Simple bar chart
                            HStack(alignment: .bottom, spacing: 6) {
                                ForEach(earningsVM.weeklyEarnings, id: \.day) { data in
                                    VStack(spacing: 4) {
                                        Text("$\(Int(data.amount))")
                                            .font(StrappedFont.caption)
                                            .foregroundColor(.strappedGray)

                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(
                                                LinearGradient(
                                                    colors: [Color.strappedGreen, Color.strappedGreenDark],
                                                    startPoint: .top,
                                                    endPoint: .bottom
                                                )
                                            )
                                            .frame(height: max(data.amount * 2, 4))

                                        Text(data.day)
                                            .font(StrappedFont.caption)
                                            .foregroundColor(.strappedGray)
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                            .frame(height: 180)
                        }
                        .strappedCard()
                        .padding(.horizontal, StrappedSpacing.md)

                        // Recent transactions
                        VStack(alignment: .leading, spacing: StrappedSpacing.md) {
                            HStack {
                                Text("Recent Transactions")
                                    .font(StrappedFont.headline)
                                    .foregroundColor(.strappedWhite)
                                Spacer()
                                Button("See All") {}
                                    .font(StrappedFont.subheadline)
                                    .foregroundColor(.strappedGreen)
                            }

                            ForEach(earningsVM.recentTransactions) { transaction in
                                TransactionRow(transaction: transaction)
                            }
                        }
                        .padding(.horizontal, StrappedSpacing.md)

                        Spacer().frame(height: StrappedSpacing.xxl)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Text("Earnings")
                        .font(StrappedFont.title3)
                        .foregroundColor(.strappedWhite)
                }
            }
            .sheet(isPresented: $showCashOut) {
                CashOutSheet(balance: earningsVM.availableBalance)
            }
        }
    }
}

struct TransactionRow: View {
    let transaction: Transaction

    var body: some View {
        HStack(spacing: StrappedSpacing.md) {
            Image(systemName: transaction.iconName)
                .font(.system(size: 24))
                .foregroundColor(transaction.type == .withdrawal ? .strappedRed : .strappedGreen)

            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.description)
                    .font(StrappedFont.headline)
                    .foregroundColor(.strappedWhite)
                    .lineLimit(1)

                Text(transaction.createdAt, style: .relative)
                    .font(StrappedFont.caption)
                    .foregroundColor(.strappedGray)
            }

            Spacer()

            Text(transaction.formattedAmount)
                .font(StrappedFont.semibold(17))
                .foregroundColor(transaction.type == .withdrawal ? .strappedRed : .strappedGreen)
        }
        .padding(StrappedSpacing.md)
        .background(Color.strappedCardBg)
        .cornerRadius(StrappedRadius.md)
    }
}

struct CashOutSheet: View {
    let balance: Double
    @Environment(\.dismiss) private var dismiss
    @State private var amount = ""
    @State private var selectedMethod: PaymentMethod = .bank

    enum PaymentMethod: String, CaseIterable {
        case bank = "Bank Account"
        case paypal = "PayPal"
        case venmo = "Venmo"

        var icon: String {
            switch self {
            case .bank: return "building.columns"
            case .paypal: return "p.circle"
            case .venmo: return "v.circle"
            }
        }
    }

    var body: some View {
        ZStack {
            Color.strappedBlack.ignoresSafeArea()

            VStack(spacing: StrappedSpacing.lg) {
                // Header
                HStack {
                    Text("Cash Out")
                        .font(StrappedFont.title2)
                        .foregroundColor(.strappedWhite)
                    Spacer()
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.strappedGray)
                    }
                }
                .padding(.horizontal, StrappedSpacing.lg)
                .padding(.top, StrappedSpacing.lg)

                // Available
                VStack(spacing: 4) {
                    Text("Available")
                        .font(StrappedFont.footnote)
                        .foregroundColor(.strappedGray)
                    Text("$\(String(format: "%.2f", balance))")
                        .font(StrappedFont.bold(36))
                        .foregroundColor(.strappedGreen)
                }

                // Amount input
                StrappedTextField(
                    placeholder: "Enter amount",
                    text: $amount,
                    icon: "dollarsign",
                    keyboardType: .decimalPad
                )
                .padding(.horizontal, StrappedSpacing.lg)

                // Quick amounts
                HStack(spacing: StrappedSpacing.sm) {
                    ForEach(["$10", "$25", "$50", "All"], id: \.self) { quickAmount in
                        Button(action: {
                            if quickAmount == "All" {
                                amount = String(format: "%.2f", balance)
                            } else {
                                amount = String(quickAmount.dropFirst())
                            }
                        }) {
                            Text(quickAmount)
                                .font(StrappedFont.subheadline)
                                .foregroundColor(.strappedGreen)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, StrappedSpacing.sm)
                                .background(Color.strappedGreen.opacity(0.15))
                                .cornerRadius(StrappedRadius.sm)
                        }
                    }
                }
                .padding(.horizontal, StrappedSpacing.lg)

                // Payment method
                VStack(alignment: .leading, spacing: StrappedSpacing.sm) {
                    Text("Payment Method")
                        .font(StrappedFont.headline)
                        .foregroundColor(.strappedWhite)

                    ForEach(PaymentMethod.allCases, id: \.self) { method in
                        Button(action: { selectedMethod = method }) {
                            HStack {
                                Image(systemName: method.icon)
                                    .font(.system(size: 20))
                                    .foregroundColor(.strappedGreen)
                                    .frame(width: 32)

                                Text(method.rawValue)
                                    .font(StrappedFont.body)
                                    .foregroundColor(.strappedWhite)

                                Spacer()

                                Image(systemName: selectedMethod == method ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(selectedMethod == method ? .strappedGreen : .strappedGray)
                            }
                            .padding(StrappedSpacing.md)
                            .background(Color.strappedCardBg)
                            .cornerRadius(StrappedRadius.md)
                            .overlay(
                                RoundedRectangle(cornerRadius: StrappedRadius.md)
                                    .stroke(selectedMethod == method ? Color.strappedGreen : Color.clear, lineWidth: 1)
                            )
                        }
                    }
                }
                .padding(.horizontal, StrappedSpacing.lg)

                Spacer()

                StrappedButton(title: "Cash Out", icon: "arrow.up.circle.fill", isDisabled: amount.isEmpty) {
                    dismiss()
                }
                .padding(.horizontal, StrappedSpacing.lg)
                .padding(.bottom, StrappedSpacing.xxl)
            }
        }
    }
}
