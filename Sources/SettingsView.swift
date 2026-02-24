import SwiftUI

struct SettingsView: View {
    @ObservedObject var networkMonitor: NetworkMonitor
    @Environment(\.dismiss) var dismiss
    @State private var showAddGroup = false
    @State private var editingGroup: DetectionGroup?
    @State private var selectedRefreshInterval: TimeInterval

    init(networkMonitor: NetworkMonitor) {
        self.networkMonitor = networkMonitor
        _selectedRefreshInterval = State(initialValue: UserDefaults.standard.double(forKey: "autoRefreshInterval"))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("设置")
                    .font(.title2)
                    .bold()
                Spacer()
                Button("完成") {
                    dismiss()
                }
            }
            .padding()

            Divider()

            // Settings content
            Form {
                Section {
                    Picker("自动刷新", selection: $selectedRefreshInterval) {
                        Text("关闭").tag(0.0)
                        Text("10 秒").tag(10.0)
                        Text("15 秒").tag(15.0)
                        Text("30 秒").tag(30.0)
                        Text("60 秒").tag(60.0)
                    }
                    .onChange(of: selectedRefreshInterval) { newValue in
                        networkMonitor.setAutoRefresh(interval: newValue)
                    }
                }

                Section {
                    HStack {
                        Text("检测分组")
                            .font(.headline)
                        Spacer()
                        Button(action: {
                            showAddGroup = true
                        }) {
                            Label("添加分组", systemImage: "plus.circle.fill")
                        }
                    }

                    ForEach(networkMonitor.groups) { group in
                        GroupRow(group: group, onEdit: {
                            editingGroup = group
                        }, onDelete: {
                            networkMonitor.deleteGroup(group)
                        })
                    }
                }

                Section {
                    Button("恢复默认分组") {
                        networkMonitor.resetToDefaults()
                    }
                }
            }
            .formStyle(.grouped)
        }
        .frame(width: 500, height: 600)
        .sheet(isPresented: $showAddGroup) {
            GroupEditView(networkMonitor: networkMonitor, group: nil)
        }
        .sheet(item: $editingGroup) { group in
            GroupEditView(networkMonitor: networkMonitor, group: group)
        }
    }
}

struct GroupRow: View {
    let group: DetectionGroup
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack {
            Image(systemName: group.icon)
                .foregroundColor(.blue)

            VStack(alignment: .leading, spacing: 2) {
                Text(group.name)
                    .font(.body)
                Text("\(group.urls.count) 个网址")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            if group.isCustom {
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                }
                .buttonStyle(.plain)

                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
                .buttonStyle(.plain)
            } else {
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }
}

struct GroupEditView: View {
    @ObservedObject var networkMonitor: NetworkMonitor
    let group: DetectionGroup?
    @Environment(\.dismiss) var dismiss

    @State private var name: String
    @State private var icon: String
    @State private var urls: [String]
    @State private var newURL: String = ""
    @State private var showIconPicker = false

    init(networkMonitor: NetworkMonitor, group: DetectionGroup?) {
        self.networkMonitor = networkMonitor
        self.group = group
        _name = State(initialValue: group?.name ?? "")
        _icon = State(initialValue: group?.icon ?? "network")
        _urls = State(initialValue: group?.urls ?? [])
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text(group == nil ? "添加分组" : "编辑分组")
                    .font(.title2)
                    .bold()
                Spacer()
                Button("取消") {
                    dismiss()
                }
                Button("保存") {
                    saveGroup()
                }
                .disabled(name.isEmpty || urls.isEmpty)
            }
            .padding()

            Divider()

            // Edit form
            Form {
                Section("基本信息") {
                    TextField("分组名称", text: $name)

                    HStack {
                        Text("图标")
                        Spacer()
                        Image(systemName: icon)
                            .font(.system(size: 20))
                            .foregroundColor(.blue)
                        Button("选择图标") {
                            showIconPicker = true
                        }
                    }
                }

                Section {
                    ForEach(Array(urls.enumerated()), id: \.offset) { index, url in
                        HStack {
                            Text(url)
                                .lineLimit(1)
                            Spacer()
                            Button(action: {
                                urls.remove(at: index)
                            }) {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundColor(.red)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    HStack {
                        TextField("https://example.com", text: $newURL)
                            .onSubmit {
                                addURL()
                            }
                        Button(action: addURL) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.green)
                        }
                        .buttonStyle(.plain)
                        .disabled(newURL.isEmpty)
                    }
                } header: {
                    Text("检测网址")
                }
            }
            .formStyle(.grouped)
        }
        .frame(width: 500, height: 500)
        .sheet(isPresented: $showIconPicker) {
            IconPicker(selectedIcon: $icon)
        }
    }

    private func addURL() {
        guard !newURL.isEmpty else { return }

        var urlToAdd = newURL.trimmingCharacters(in: .whitespaces)

        // Add https:// if no protocol specified
        if !urlToAdd.hasPrefix("http://") && !urlToAdd.hasPrefix("https://") {
            urlToAdd = "https://" + urlToAdd
        }

        if !urls.contains(urlToAdd) {
            urls.append(urlToAdd)
            newURL = ""
        }
    }

    private func saveGroup() {
        if let existingGroup = group {
            // Update existing group
            var updated = existingGroup
            updated.name = name
            updated.icon = icon
            updated.urls = urls
            networkMonitor.updateGroup(updated)
        } else {
            // Create new group
            let newGroup = DetectionGroup(
                name: name,
                icon: icon,
                urls: urls,
                isCustom: true
            )
            networkMonitor.addGroup(newGroup)
        }
        dismiss()
    }
}
