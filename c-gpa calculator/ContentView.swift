// ContentView.swift
// CGPA + Standard Calculator — Modern UI with Animations
// Created by shafeek macbook pro on 11/03/2026.

import SwiftUI

// MARK: - Color Theme
extension Color {
    static let bgDark     = Color(red: 0.06, green: 0.06, blue: 0.10)
    static let bgCard     = Color(red: 0.11, green: 0.11, blue: 0.17)
    static let accent     = Color(red: 0.45, green: 0.82, blue: 1.00)
    static let accentGlow = Color(red: 0.45, green: 0.82, blue: 1.00).opacity(0.18)
    static let gold       = Color(red: 1.00, green: 0.84, blue: 0.40)
    static let dangerRed  = Color(red: 1.00, green: 0.38, blue: 0.38)
    static let textPrim   = Color.white
    static let textSec    = Color(white: 0.65)
}

// MARK: - Data Models (CGPA)
struct Course: Identifiable {
    let id = UUID()
    var name: String = ""
    var credits: String = ""
    var grade: String = "A"
}

struct SemesterData {
    var courses: [Course] = [Course()]
}

let gradePoints: [String: Double] = [
    "A+": 4.0, "A": 4.0, "A-": 3.7,
    "B+": 3.3, "B": 3.0, "B-": 2.7,
    "C+": 2.3, "C": 2.0, "C-": 1.7,
    "D+": 1.3, "D": 1.0, "F": 0.0
]
let gradeOptions = ["A+","A","A-","B+","B","B-","C+","C","C-","D+","D","F"]

// MARK: - Root: Welcome → Main
struct ContentView: View {
    @State private var showWelcome = true

    var body: some View {
        ZStack {
            if showWelcome {
                WelcomeView(onStart: {
                    withAnimation(.easeInOut(duration: 0.7)) { showWelcome = false }
                })
                .transition(.asymmetric(
                    insertion: .opacity,
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
            } else {
                MainTabView()
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .opacity
                    ))
            }
        }
        .animation(.easeInOut(duration: 0.7), value: showWelcome)
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.bgDark.ignoresSafeArea()

            // Content fills full screen; each child adds its own bottom padding = tabBarHeight
            TabView(selection: $selectedTab) {
                CGPAView()
                    .tag(0)
                StandardCalculatorView()
                    .tag(1)
            }
            #if os(iOS)
            .tabViewStyle(.page(indexDisplayMode: .never))
            #endif
            .animation(.spring(response: 0.45, dampingFraction: 0.8), value: selectedTab)
            .ignoresSafeArea(edges: .bottom)

            // Tab bar always on top, but content is padded so nothing hides under it
            customTabBar
        }
    }

    // Height used by children to reserve space
    static let tabBarHeight: CGFloat = 64

    var customTabBar: some View {
        HStack(spacing: 0) {
            tabItem(icon: "graduationcap.fill", label: "CGPA", tag: 0)
            tabItem(icon: "function",           label: "Calculator", tag: 1)
        }
        .padding(.horizontal, 24)
        .frame(height: MainTabView.tabBarHeight)
        .background(
            Color.bgCard
                .overlay(
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(Color.white.opacity(0.10)),
                    alignment: .top
                )
                .ignoresSafeArea(edges: .bottom)
        )
        .shadow(color: .black.opacity(0.45), radius: 16, x: 0, y: -6)
    }

    func tabItem(icon: String, label: String, tag: Int) -> some View {
        let selected = selectedTab == tag
        return Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                selectedTab = tag
            }
        } label: {
            HStack(spacing: selected ? 8 : 0) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(
                        selected
                        ? AnyShapeStyle(LinearGradient(colors: [Color.accent, Color.gold],
                                                       startPoint: .leading, endPoint: .trailing))
                        : AnyShapeStyle(Color.textSec)
                    )

                if selected {
                    Text(label)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(colors: [Color.accent, Color.gold],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .transition(.opacity.combined(with: .scale(scale: 0.8, anchor: .leading)))
                }
            }
            .padding(.vertical, 10)
            .padding(.horizontal, selected ? 20 : 16)
            .background(
                selected
                ? AnyView(Capsule().fill(Color.accentGlow)
                    .overlay(Capsule().stroke(Color.accent.opacity(0.3), lineWidth: 1)))
                : AnyView(Color.clear)
            )
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Welcome View
struct WelcomeView: View {
    var onStart: () -> Void

    @State private var logoScale: CGFloat = 0.4
    @State private var logoOpacity: Double = 0
    @State private var titleOffset: CGFloat = 40
    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var buttonOpacity: Double = 0
    @State private var buttonScale: CGFloat = 0.85
    @State private var orbAngle: Double = 0
    @State private var glowPulse: Bool = false
    @State private var particleOpacity: Double = 0

    let stars: [(x: CGFloat, y: CGFloat, size: CGFloat, opacity: Double)] = (0..<60).map { _ in
        (x: CGFloat.random(in: 0...1),
         y: CGFloat.random(in: 0...1),
         size: CGFloat.random(in: 1...3),
         opacity: Double.random(in: 0.2...0.9))
    }

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()

            GeometryReader { geo in
                ForEach(0..<stars.count, id: \.self) { i in
                    Circle()
                        .fill(Color.white)
                        .frame(width: stars[i].size, height: stars[i].size)
                        .position(x: stars[i].x * geo.size.width, y: stars[i].y * geo.size.height)
                        .opacity(particleOpacity * stars[i].opacity)
                }
            }.ignoresSafeArea()

            GeometryReader { geo in
                let cx = geo.size.width / 2
                let cy = geo.size.height * 0.36
                Ellipse().stroke(Color.accent.opacity(0.12), lineWidth: 1)
                    .frame(width: 280, height: 80)
                    .rotationEffect(.degrees(orbAngle))
                    .position(x: cx, y: cy)
                Ellipse().stroke(Color.gold.opacity(0.10), lineWidth: 1)
                    .frame(width: 340, height: 100)
                    .rotationEffect(.degrees(-orbAngle * 0.7))
                    .position(x: cx, y: cy)
                Circle()
                    .fill(RadialGradient(
                        colors: [Color.accent.opacity(glowPulse ? 0.25 : 0.12), .clear],
                        center: .center, startRadius: 0, endRadius: 200))
                    .frame(width: 400, height: 400)
                    .position(x: cx, y: cy)
                    .animation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true), value: glowPulse)
            }.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()
                ZStack {
                    Circle().fill(Color.accentGlow).frame(width: 130, height: 130)
                    Circle().stroke(Color.accent.opacity(0.4), lineWidth: 1.5).frame(width: 130, height: 130)
                    Image(systemName: "graduationcap.fill")
                        .font(.system(size: 58, weight: .medium))
                        .foregroundStyle(LinearGradient(colors: [Color.accent, Color.gold],
                                                        startPoint: .topLeading, endPoint: .bottomTrailing))
                }
                .scaleEffect(logoScale).opacity(logoOpacity).padding(.bottom, 36)

                VStack(spacing: 8) {
                    Text("CGPA")
                        .font(.system(size: 60, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(colors: [Color.accent, Color.white, Color.gold],
                                                        startPoint: .leading, endPoint: .trailing))
                        .tracking(6)
                    Text("CALCULATOR")
                        .font(.system(size: 18, weight: .semibold, design: .monospaced))
                        .foregroundColor(Color.textSec).tracking(8)
                }
                .offset(y: titleOffset).opacity(titleOpacity).padding(.bottom, 18)

                VStack(spacing: 6) {
                    Text("Track your academic journey")
                        .font(.system(size: 16, weight: .regular, design: .rounded)).foregroundColor(Color.textSec)
                    Text("with precision & style")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundStyle(LinearGradient(colors: [Color.accent, Color.gold],
                                                        startPoint: .leading, endPoint: .trailing))
                }
                .opacity(subtitleOpacity).padding(.bottom, 60)

                HStack(spacing: 12) {
                    FeaturePill(icon: "chart.line.uptrend.xyaxis", text: "GPA Tracking")
                    FeaturePill(icon: "square.stack.3d.up.fill", text: "Multi-Semester")
                    FeaturePill(icon: "function", text: "Calculator")
                }
                .opacity(subtitleOpacity).padding(.bottom, 50)

                Button(action: onStart) {
                    HStack(spacing: 12) {
                        Text("Get Started").font(.system(size: 18, weight: .bold, design: .rounded))
                        Image(systemName: "arrow.right.circle.fill").font(.system(size: 20))
                    }
                    .foregroundColor(.black).frame(maxWidth: .infinity).padding(.vertical, 18)
                    .background(LinearGradient(colors: [Color.accent, Color.gold],
                                               startPoint: .leading, endPoint: .trailing))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: Color.accent.opacity(0.5), radius: 20, x: 0, y: 8)
                }
                .scaleEffect(buttonScale).opacity(buttonOpacity)
                .padding(.horizontal, 40).padding(.bottom, 20)

                Text("v1.0  •  Academic & Calc Edition")
                    .font(.system(size: 12, weight: .regular, design: .monospaced))
                    .foregroundColor(Color.textSec.opacity(0.5)).opacity(buttonOpacity)
                Spacer()
            }
        }
        .onAppear { startAnimations() }
    }

    func startAnimations() {
        withAnimation(.easeOut(duration: 0.6).delay(0.1)) { logoScale = 1.0; logoOpacity = 1.0 }
        withAnimation(.easeOut(duration: 0.6).delay(0.35)) { titleOffset = 0; titleOpacity = 1.0 }
        withAnimation(.easeOut(duration: 0.5).delay(0.55)) { subtitleOpacity = 1.0 }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.75)) {
            buttonOpacity = 1.0; buttonScale = 1.0
        }
        withAnimation(.easeIn(duration: 1.2).delay(0.05)) { particleOpacity = 1.0 }
        withAnimation(.linear(duration: 12).repeatForever(autoreverses: false)) { orbAngle = 360 }
        glowPulse = true
    }
}

struct FeaturePill: View {
    let icon: String
    let text: String
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon).font(.system(size: 11, weight: .semibold)).foregroundColor(Color.accent)
            Text(text).font(.system(size: 11, weight: .medium, design: .rounded)).foregroundColor(Color.textSec)
        }
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background(Color.bgCard)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.accent.opacity(0.2), lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

// MARK: - CGPA View
struct CGPAView: View {
    @State private var semesters: [SemesterData] = [SemesterData()]
    @State private var selectedTab: Int = 0
    @State private var headerVisible = false
    @State private var showResult = false
    @State private var cgpa: Double = 0
    @State private var pulseCGPA = false

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()
            VStack(spacing: 0) {
                cgpaHeader.opacity(headerVisible ? 1 : 0).offset(y: headerVisible ? 0 : -20)
                if showResult {
                    cgpaCard
                        .transition(.scale(scale: 0.85).combined(with: .opacity))
                        .padding(.horizontal, 20).padding(.top, 12)
                }
                semesterTabBar.padding(.top, 12)
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach($semesters[selectedTab].courses) { $course in
                            CourseRow(course: $course, onDelete: {
                                deleteCourse(course, from: selectedTab)
                            })
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)))
                        }
                        addCourseButton.padding(.top, 4)
                    }
                    .padding(.horizontal, 20).padding(.vertical, 16).padding(.bottom, MainTabView.tabBarHeight + 8)
                }
                cgpaBottomBar
            }
        }
        .onAppear { withAnimation(.easeOut(duration: 0.5).delay(0.1)) { headerVisible = true } }
    }

    var cgpaHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("CGPA Calculator")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundStyle(LinearGradient(colors: [Color.accent, Color.gold],
                                                    startPoint: .leading, endPoint: .trailing))
                Text("Enter your courses & grades")
                    .font(.system(size: 13, weight: .regular, design: .rounded)).foregroundColor(Color.textSec)
            }
            Spacer()
            Image(systemName: "graduationcap.fill")
                .font(.system(size: 26))
                .foregroundStyle(LinearGradient(colors: [Color.accent, Color.gold], startPoint: .top, endPoint: .bottom))
                .padding(12).background(Color.bgCard).clipShape(Circle())
                .overlay(Circle().stroke(Color.accent.opacity(0.3), lineWidth: 1))
        }
        .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 8)
    }

    var cgpaCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(LinearGradient(
                    colors: [Color(red:0.12,green:0.20,blue:0.30), Color(red:0.10,green:0.14,blue:0.22)],
                    startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(LinearGradient(colors: [Color.accent.opacity(0.6), Color.gold.opacity(0.3)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.5))
                .shadow(color: Color.accent.opacity(0.3), radius: pulseCGPA ? 20 : 10, x: 0, y: 6)
                .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: pulseCGPA)

            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("YOUR CGPA")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.textSec).tracking(3)
                    Text(String(format: "%.2f", cgpa))
                        .font(.system(size: 52, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(colors: [Color.accent, Color.gold],
                                                        startPoint: .leading, endPoint: .trailing))
                        .contentTransition(.numericText())
                    Text(letterGrade(for: cgpa))
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(gradeColor(for: cgpa))
                }
                Spacer()
                VStack(spacing: 16) {
                    statBadge(label: "Semesters", value: "\(semesters.count)")
                    statBadge(label: "Courses", value: "\(semesters.flatMap { $0.courses }.count)")
                    statBadge(label: "Credits", value: "\(totalCredits())")
                }
            }.padding(24)
        }
        .onAppear { pulseCGPA = true }
    }

    func statBadge(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.system(size: 20, weight: .bold, design: .rounded)).foregroundColor(Color.accent)
            Text(label).font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundColor(Color.textSec).multilineTextAlignment(.center)
        }
        .frame(width: 70).padding(.vertical, 10)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    var semesterTabBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(0..<semesters.count, id: \.self) { i in
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { selectedTab = i }
                    } label: {
                        Text("Sem \(i + 1)")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundColor(selectedTab == i ? .black : Color.textSec)
                            .padding(.horizontal, 16).padding(.vertical, 8)
                            .background(selectedTab == i
                                ? AnyView(LinearGradient(colors: [Color.accent, Color.gold],
                                                         startPoint: .leading, endPoint: .trailing))
                                : AnyView(Color.bgCard))
                            .clipShape(Capsule())
                    }
                }
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        semesters.append(SemesterData())
                        selectedTab = semesters.count - 1
                        showResult = false
                    }
                } label: {
                    Image(systemName: "plus").font(.system(size: 14, weight: .bold)).foregroundColor(Color.accent)
                        .padding(9).background(Color.bgCard).clipShape(Circle())
                        .overlay(Circle().stroke(Color.accent.opacity(0.4), lineWidth: 1))
                }
                if semesters.count > 1 {
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            semesters.remove(at: selectedTab)
                            selectedTab = max(0, selectedTab - 1)
                            showResult = false
                        }
                    } label: {
                        Image(systemName: "minus").font(.system(size: 14, weight: .bold)).foregroundColor(Color.dangerRed)
                            .padding(9).background(Color.bgCard).clipShape(Circle())
                            .overlay(Circle().stroke(Color.dangerRed.opacity(0.4), lineWidth: 1))
                    }
                }
            }.padding(.horizontal, 20)
        }
    }

    var addCourseButton: some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                semesters[selectedTab].courses.append(Course())
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus.circle.fill").font(.system(size: 16)).foregroundColor(Color.accent)
                Text("Add Course").font(.system(size: 15, weight: .semibold, design: .rounded)).foregroundColor(Color.accent)
            }
            .frame(maxWidth: .infinity).padding(.vertical, 14)
            .background(Color.accentGlow)
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                .foregroundColor(Color.accent.opacity(0.35)))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    var cgpaBottomBar: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                    semesters[selectedTab].courses = [Course()]; showResult = false
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.counterclockwise").font(.system(size: 14, weight: .semibold))
                    Text("Reset").font(.system(size: 15, weight: .semibold, design: .rounded))
                }
                .foregroundColor(Color.textSec).frame(maxWidth: .infinity).padding(.vertical, 16)
                .background(Color.bgCard)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.08), lineWidth: 1))
            }
            Button {
                let result = calculateCGPA()
                withAnimation(.spring(response: 0.5, dampingFraction: 0.72)) { cgpa = result; showResult = true }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "function").font(.system(size: 16, weight: .bold))
                    Text("Calculate CGPA").font(.system(size: 15, weight: .bold, design: .rounded))
                }
                .foregroundColor(.black).frame(maxWidth: .infinity).padding(.vertical, 16)
                .background(LinearGradient(colors: [Color.accent, Color.gold],
                                           startPoint: .leading, endPoint: .trailing))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: Color.accent.opacity(0.4), radius: 12, x: 0, y: 6)
            }
        }
        .padding(.horizontal, 30).padding(.vertical, 120)
        .background(Color.bgDark.opacity(0.95)
            .shadow(.drop(color: .black.opacity(0.3), radius: 10, y: -4)))    }

    func calculateCGPA() -> Double {
        var pts = 0.0, creds = 0.0
        for sem in semesters {
            for c in sem.courses {
                if let cr = Double(c.credits), let gp = gradePoints[c.grade], cr > 0 {
                    pts += gp * cr; creds += cr
                }
            }
        }
        return creds > 0 ? pts / creds : 0.0
    }
    func totalCredits() -> Int {
        semesters.flatMap { $0.courses }.compactMap { Int($0.credits) }.reduce(0, +)
    }
    func deleteCourse(_ course: Course, from index: Int) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
            semesters[index].courses.removeAll { $0.id == course.id }
        }
    }
    func letterGrade(for gpa: Double) -> String {
        switch gpa {
        case 3.7...: return "Outstanding — A Range"
        case 3.0..<3.7: return "Good Standing — B Range"
        case 2.0..<3.0: return "Satisfactory — C Range"
        case 1.0..<2.0: return "Below Average — D Range"
        default: return "Failing — F Range"
        }
    }
    func gradeColor(for gpa: Double) -> Color {
        switch gpa {
        case 3.7...: return Color.gold
        case 3.0..<3.7: return Color.accent
        case 2.0..<3.0: return Color(red:0.5,green:0.9,blue:0.5)
        case 1.0..<2.0: return Color.orange
        default: return Color.dangerRed
        }
    }
}

// MARK: - Course Row
struct CourseRow: View {
    @Binding var course: Course
    var onDelete: () -> Void
    @State private var appear = false

    var body: some View {
        VStack(spacing: 10) {
            courseNameRow
            courseDetailsRow
        }
        .padding(14).background(Color.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.white.opacity(0.07), lineWidth: 1))
        .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 3)
        .scaleEffect(appear ? 1 : 0.92).opacity(appear ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.75).delay(0.05)) { appear = true }
        }
    }

    var courseNameRow: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "book.closed.fill").font(.system(size: 13)).foregroundColor(Color.accent.opacity(0.7))
                TextField("Course name", text: $course.name)
                    .font(.system(size: 14, weight: .medium, design: .rounded)).foregroundColor(Color.textPrim)
            }
            .padding(12).background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill").font(.system(size: 20))
                    .foregroundColor(Color.dangerRed.opacity(0.7))
            }
        }
    }

    var courseDetailsRow: some View {
        HStack(spacing: 10) {
            creditsField
            gradeField
            gradePointsDisplay
        }
    }

    var creditsField: some View {
        HStack(spacing: 6) {
            Image(systemName: "creditcard.fill").font(.system(size: 11)).foregroundColor(Color.gold.opacity(0.8))
            TextField("Credits", text: $course.credits)
                .font(.system(size: 14, weight: .medium, design: .monospaced)).foregroundColor(Color.textPrim)
                .keyboardType(UIKeyboardType.decimalPad)
                .submitLabel(.done)
        }
        .padding(12).background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)).frame(maxWidth: 120)
    }

    var gradeField: some View {
        HStack(spacing: 6) {
            Image(systemName: "star.fill").font(.system(size: 11)).foregroundColor(Color.gold.opacity(0.8))
            Picker("Grade", selection: $course.grade) {
                ForEach(gradeOptions, id: \.self) { g in Text(g).tag(g) }
            }
            .pickerStyle(.menu).tint(Color.accent)
        }
        .padding(12).background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)).frame(maxWidth: .infinity)
    }

    var gradePointsDisplay: some View {
        Text(String(format: "%.1f", gradePoints[course.grade] ?? 0))
            .font(.system(size: 15, weight: .bold, design: .monospaced))
            .foregroundStyle(LinearGradient(colors: [Color.accent, Color.gold], startPoint: .top, endPoint: .bottom))
            .frame(width: 42).padding(.vertical, 12)
            .background(Color.accentGlow)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.accent.opacity(0.3), lineWidth: 1))
    }
}

// MARK: - Standard Calculator
enum CalcOperation { case add, subtract, multiply, divide, none }

enum CalcButton: Hashable {
    case num(String)
    case op(String)
    case funcBtn(String)
    case eq

    var label: String {
        switch self {
        case .num(let s): return s
        case .op(let s): return s
        case .funcBtn(let s): return s
        case .eq: return "="
        }
    }
    var isOp: Bool { if case .op = self { return true }; return false }
    var isFunc: Bool { if case .funcBtn = self { return true }; return false }
    var isEq: Bool { if case .eq = self { return true }; return false }
    var isNum: Bool { if case .num = self { return true }; return false }
}

struct StandardCalculatorView: View {
    @State private var display: String = "0"
    @State private var expressionLine: String = ""
    @State private var storedValue: Double = 0
    @State private var currentOp: CalcOperation = .none
    @State private var shouldReset = false
    @State private var resultFlash = false
    @State private var displayShake = false
    @State private var pressedBtn: CalcButton? = nil
    @State private var appeared = false

    // 5 rows
    let rows: [[CalcButton]] = [
        [.funcBtn("AC"), .funcBtn("±"), .funcBtn("%"), .op("÷")],
        [.num("7"),      .num("8"),     .num("9"),     .op("×")],
        [.num("4"),      .num("5"),     .num("6"),     .op("−")],
        [.num("1"),      .num("2"),     .num("3"),     .op("+")],
        [.num("0"),      .num("."),     .eq           ]
    ]

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()

            // Gold ambient glow top-right
            GeometryReader { geo in
                Circle()
                    .fill(RadialGradient(
                        colors: [Color.gold.opacity(0.10), .clear],
                        center: .center, startRadius: 0, endRadius: 280))
                    .frame(width: 560, height: 560)
                    .position(x: geo.size.width * 0.85, y: geo.size.height * 0.18)
                Circle()
                    .fill(RadialGradient(
                        colors: [Color.accent.opacity(0.07), .clear],
                        center: .center, startRadius: 0, endRadius: 200))
                    .frame(width: 400, height: 400)
                    .position(x: geo.size.width * 0.15, y: geo.size.height * 0.65)
            }.ignoresSafeArea()

            GeometryReader { geo in
                let safeBottom = geo.safeAreaInsets.bottom
                let tabBar = MainTabView.tabBarHeight
                let availableH = geo.size.height - safeBottom - tabBar

                // Header height ~72, display ~110, spacing, then buttons fill rest
                let headerH: CGFloat = 72
                let displayH: CGFloat = 110
                let topPad: CGFloat = 12
                let btnAreaH = availableH - headerH - displayH - topPad - 16
                let numRows: CGFloat = 5
                let btnSpacing: CGFloat = 10
                let btnH = max(56, (btnAreaH - btnSpacing * (numRows - 1)) / numRows)

                VStack(spacing: 0) {
                    // Header
                    calcHeader
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : -24)
                        .frame(height: headerH)

                    // Display
                    displayPanel
                        .padding(.horizontal, 18)
                        .padding(.top, topPad)
                        .opacity(appeared ? 1 : 0)
                        .scaleEffect(appeared ? 1 : 0.94)

                    Spacer(minLength: 8)

                    // Buttons — height computed to fill remaining space
                    VStack(spacing: btnSpacing) {
                        ForEach(rows.indices, id: \.self) { rowIdx in
                            HStack(spacing: btnSpacing) {
                                ForEach(rows[rowIdx], id: \.label) { btn in
                                    buttonView(btn, height: btnH)
                                }
                            }
                            .frame(height: btnH)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, tabBar + (safeBottom > 0 ? 0 : 12))
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 40)
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.78).delay(0.08)) {
                appeared = true
            }
        }
    }

    // MARK: Header
    var calcHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Calculator")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundStyle(LinearGradient(colors: [Color.gold, Color.accent],
                                                    startPoint: .leading, endPoint: .trailing))
                Text("Standard arithmetic")
                    .font(.system(size: 13, weight: .regular, design: .rounded)).foregroundColor(Color.textSec)
            }
            Spacer()
            ZStack {
                Circle().fill(Color(red:0.16,green:0.14,blue:0.08)).frame(width: 50, height: 50)
                Circle().stroke(Color.gold.opacity(0.3), lineWidth: 1).frame(width: 50, height: 50)
                Image(systemName: "plusminus.circle.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(LinearGradient(colors: [Color.gold, Color.accent], startPoint: .top, endPoint: .bottom))
            }
        }
        .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 4)
    }

    // MARK: Display Panel
    var displayPanel: some View {
        VStack(alignment: .trailing, spacing: 6) {
            // History / expression
            Text(expressionLine.isEmpty ? " " : expressionLine)
                .font(.system(size: 17, weight: .light, design: .monospaced))
                .foregroundColor(Color.textSec.opacity(0.8))
                .lineLimit(1).minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .animation(.easeOut(duration: 0.2), value: expressionLine)

            // Main number
            Text(display)
                .font(.system(size: dynamicFontSize, weight: .bold, design: .rounded))
                .foregroundStyle(
                    resultFlash
                    ? AnyShapeStyle(LinearGradient(colors: [Color.gold, Color.accent],
                                                   startPoint: .leading, endPoint: .trailing))
                    : AnyShapeStyle(Color.white)
                )
                .lineLimit(1).minimumScaleFactor(0.25)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .contentTransition(.numericText(countsDown: false))
                .offset(x: displayShake ? -10 : 0)
        }
        .padding(.horizontal, 26).padding(.vertical, 22)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(LinearGradient(
                        colors: [Color(red:0.12,green:0.11,blue:0.18), Color.bgCard],
                        startPoint: .topLeading, endPoint: .bottomTrailing))
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(LinearGradient(
                        colors: [Color.gold.opacity(0.35), Color.accent.opacity(0.15)],
                        startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.5)
            }
        )
        .shadow(color: Color.gold.opacity(0.10), radius: 24, x: 0, y: 8)
    }

    var dynamicFontSize: CGFloat {
        let n = display.count
        if n <= 5 { return 72 }
        if n <= 9 { return 56 }
        if n <= 13 { return 42 }
        return 32
    }

    // MARK: Button View
    @ViewBuilder
    func buttonView(_ btn: CalcButton, height: CGFloat = 72) -> some View {
        let isWideZero = btn.label == "0"
        let isActive   = activeOp(btn)
        let pressed    = pressedBtn == btn
        let fontSize: CGFloat = height < 64 ? (btn.isFunc ? 17 : 24) : (btn.isOp ? 26 : btn.isFunc ? 20 : 30)
        let radius: CGFloat = min(22, height * 0.28)

        if isWideZero {
            Button { tap(btn) } label: {
                HStack {
                    Text("0")
                        .font(.system(size: fontSize, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.leading, 28)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(numberBG())
                .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: radius).stroke(Color.white.opacity(0.04), lineWidth: 1))
                .shadow(color: .black.opacity(0.2), radius: 6, x: 0, y: 3)
            }
            .scaleEffect(pressed ? 0.88 : 1.0)
            // Invisible sibling keeps the last row at 4-column grid alignment
            Color.clear.frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            Button { tap(btn) } label: {
                Text(btn.label)
                    .font(.system(size: fontSize, weight: .bold, design: .rounded))
                    .foregroundColor(labelColor(btn, isActive: isActive))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(bgView(btn, isActive: isActive))
                    .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: radius)
                            .stroke(strokeColor(btn, isActive: isActive), lineWidth: 1)
                    )
                    .shadow(color: shadowColor(btn), radius: btn.isEq ? 14 : 5, x: 0, y: 3)
            }
            .scaleEffect(pressed ? 0.88 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.55), value: pressed)
        }
    }

    func labelColor(_ btn: CalcButton, isActive: Bool) -> Color {
        if btn.isEq { return .black }
        if btn.isOp { return isActive ? .black : Color.gold }
        if btn.isFunc { return Color(red:0.08,green:0.08,blue:0.12) }
        return .white
    }

    @ViewBuilder
    func bgView(_ btn: CalcButton, isActive: Bool) -> some View {
        if btn.isEq {
            LinearGradient(colors: [Color.accent, Color.gold], startPoint: .topLeading, endPoint: .bottomTrailing)
        } else if btn.isOp {
            if isActive {
                LinearGradient(colors: [Color.gold, Color(red:1,green:0.65,blue:0.1)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
            } else {
                Color(red: 0.19, green: 0.16, blue: 0.09)
            }
        } else if btn.isFunc {
            Color(red: 0.72, green: 0.72, blue: 0.76)
        } else {
            numberBG()
        }
    }

    func numberBG() -> some View {
        LinearGradient(
            colors: [Color(red:0.14,green:0.14,blue:0.20), Color(red:0.11,green:0.11,blue:0.17)],
            startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    func strokeColor(_ btn: CalcButton, isActive: Bool) -> Color {
        if btn.isEq { return Color.clear }
        if btn.isOp { return isActive ? Color.clear : Color.gold.opacity(0.25) }
        if btn.isFunc { return Color.clear }
        return Color.white.opacity(0.05)
    }

    func shadowColor(_ btn: CalcButton) -> Color {
        if btn.isEq { return Color.accent.opacity(0.45) }
        if btn.isOp { return Color.gold.opacity(0.20) }
        return Color.black.opacity(0.20)
    }

    func activeOp(_ btn: CalcButton) -> Bool {
        guard btn.isOp else { return false }
        switch currentOp {
        case .add:      return btn.label == "+"
        case .subtract: return btn.label == "−"
        case .multiply: return btn.label == "×"
        case .divide:   return btn.label == "÷"
        case .none:     return false
        }
    }

    // MARK: Input Handling
    func tap(_ btn: CalcButton) {
        // Press animation
        pressedBtn = btn
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) { pressedBtn = nil }

        switch btn {
        case .funcBtn("AC"):
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                display = "0"; storedValue = 0
                currentOp = .none; expressionLine = ""
                shouldReset = false
            }

        case .funcBtn("±"):
            if let v = Double(display) { display = formatNum(-v) }

        case .funcBtn("%"):
            if let v = Double(display) { display = formatNum(v / 100) }

        case .op(let sym):
            if let v = Double(display) {
                if !shouldReset && currentOp != .none { evaluate(with: v) } else { storedValue = v }
                expressionLine = "\(display) \(sym)"
                currentOp = opFor(sym)
                shouldReset = true
            }

        case .eq:
            if let v = Double(display) { evaluate(with: v) }
            currentOp = .none

        case .num("."):
            if shouldReset { display = "0"; shouldReset = false }
            if !display.contains(".") { display += "." }

        case .num(let d):
            if shouldReset || display == "0" {
                display = d; shouldReset = false
            } else {
                if display.count < 15 { display += d }
            }

        default: break
        }
    }

    func evaluate(with current: Double) {
        var result = storedValue
        switch currentOp {
        case .add:      result = storedValue + current
        case .subtract: result = storedValue - current
        case .multiply: result = storedValue * current
        case .divide:
            guard current != 0 else {
                triggerShake(); display = "Error"; expressionLine = ""
                shouldReset = true; return
            }
            result = storedValue / current
        case .none: return
        }
        expressionLine += " \(display) ="
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            display = formatNum(result)
            resultFlash = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            withAnimation { resultFlash = false }
        }
        storedValue = result
        shouldReset = true
    }

    func triggerShake() {
        withAnimation(.default.repeatCount(4, autoreverses: true).speed(8)) { displayShake = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { displayShake = false }
    }

    func formatNum(_ v: Double) -> String {
        if v.isNaN || v.isInfinite { return "Error" }
        if v == Double(Int64(v)) && abs(v) < 1e15 { return String(Int64(v)) }
        return String(format: "%.10g", v)
    }

    func opFor(_ s: String) -> CalcOperation {
        switch s {
        case "+": return .add
        case "−": return .subtract
        case "×": return .multiply
        case "÷": return .divide
        default:  return .none
        }
    }
}

// MARK: - Preview
#Preview {
    ContentView()
}
