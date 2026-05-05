import SwiftUI

struct ContactSupportView: View {
    @State private var feedbackText = ""
    @State private var feedbackType: FeedbackType = .bug
    @State private var isSending = false
    @State private var showSuccess = false

    enum FeedbackType: String, CaseIterable {
        case bug = "Bug Report"
        case feature = "Feature Request"
        case question = "Question"
        case other = "Other"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Feedback Type") {
                    Picker("Type", selection: $feedbackType) {
                        ForEach(FeedbackType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section("Your Message") {
                    TextField("Describe your issue or suggestion...", text: $feedbackText, axis: .vertical)
                        .lineLimit(5...10)
                }
                Section {
                    Button(action: sendFeedback) {
                        if isSending {
                            ProgressView()
                                .tint(.white)
                                .frame(maxWidth: .infinity)
                        } else {
                            Text("Send Feedback")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .disabled(feedbackText.isEmpty || isSending)
                }
                Section {
                    Link(destination: URL(string: "mailto:iocompile67692@gmail.com?subject=ClockPunch%20Support")!) {
                        HStack {
                            Image(systemName: "envelope.fill")
                            Text("Email Support")
                        }
                    }
                }
            }
            .navigationTitle("Contact Support")
            .alert("Thank You!", isPresented: $showSuccess) {
                Button("OK") { }
            } message: {
                Text("Your feedback has been sent. We'll get back to you soon.")
            }
        }
    }

    private func sendFeedback() {
        isSending = true
        let subject = "[ClockPunch] \(feedbackType.rawValue)"
        let body = feedbackText.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        if let url = URL(string: "mailto:iocompile67692@gmail.com?subject=\(subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")&body=\(body)") {
            UIApplication.shared.open(url)
        }
        isSending = false
        showSuccess = true
        feedbackText = ""
    }
}
