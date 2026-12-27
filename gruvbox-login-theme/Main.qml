import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import QtQuick.Window
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: isTargetScreen ? (config.stringValue("backgroundColor") || "#32302f")
                          : (config.stringValue("otherScreenColor") || "#282828")

    property int sessionIndex: sessionModel.lastIndex
    property int userIndex: userModel.lastIndex
    property string errorMessage: ""
    property string cream: config.stringValue("creamColor") || "#d5c4a1"
    property string darkInk: config.stringValue("darkTextColor") || "#282828"
    property string pixelFont: config.stringValue("fontFamily") || "Monospace"

    // SDDM loads one copy of this file per output. `Screen.name` is the output
    // *this* copy is on (e.g. "DP-2"). If no output has that name, fall back to
    // SDDM's primary screen so the login UI never disappears entirely.
    property string targetScreen: config.stringValue("targetScreen") || "DP-2"
    property bool targetExists: {
        var screens = Qt.application.screens
        for (var i = 0; i < screens.length; i++)
            if (screens[i].name === targetScreen) return true
        return false
    }
    property bool isTargetScreen: targetExists ? Screen.name === targetScreen
                                               : primaryScreen

    Image {
        id: bg
        anchors.fill: parent
        source: config.stringValue("background") || ""
        fillMode: Image.PreserveAspectCrop
        smooth: false // keeps pixel art crisp
        visible: root.isTargetScreen && status === Image.Ready
    }

    // Only show clock and login controls on DP-2
    Item {
        id: mainScreenContent
        anchors.fill: parent
        visible: root.isTargetScreen

        // Live Clock inside the top-left cream rectangle
        Item {
            x: parent.width * 0.041
            y: parent.height * 0.050
            width: parent.width * 0.285
            height: parent.height * 0.155

            Column {
                anchors.centerIn: parent
                spacing: 2

                Text {
                    id: timeLabel
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: root.darkInk
                    font.family: root.pixelFont
                    font.pixelSize: Math.round(root.height * 0.056)
                    font.bold: true
                    font.hintingPreference: Font.PreferNoHinting
                    text: Qt.formatTime(new Date(), "HH:mm")
                }

                Text {
                    id: dateLabel
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: root.darkInk
                    opacity: 0.85
                    font.family: root.pixelFont
                    font.pixelSize: Math.round(root.height * 0.017)
                    font.bold: true
                    font.hintingPreference: Font.PreferNoHinting
                    text: Qt.formatDate(new Date(), "ddd, MMM d")
                }
            }

            Timer {
                interval: 1000
                running: true
                repeat: true
                onTriggered: {
                    var now = new Date()
                    timeLabel.text = Qt.formatTime(now, "HH:mm")
                    dateLabel.text = Qt.formatDate(now, "ddd, MMM d")
                }
            }
        }

        // Floating Login Controls below the birds (no outer card)
        ColumnLayout {
            id: loginLayout
            width: 320
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: parent.height * 0.05
            spacing: 10

            // User Selector (cream box)
            Controls.ComboBox {
                id: userSelector
                Layout.fillWidth: true
                implicitHeight: 34
                model: userModel
                textRole: "name"
                currentIndex: root.userIndex
                onActivated: index => root.userIndex = index

                contentItem: Text {
                    leftPadding: 10
                    text: userSelector.displayText
                    color: root.darkInk
                    font.family: root.pixelFont
                    font.pixelSize: 14
                    font.bold: true
                    verticalAlignment: Text.AlignVCenter
                }

                background: Rectangle {
                    color: root.cream
                    border.color: root.darkInk
                    border.width: 2
                }
            }

            // Password Input (cream box)
            Controls.TextField {
                id: passwordInput
                Layout.fillWidth: true
                implicitHeight: 34
                placeholderText: "Password"
                placeholderTextColor: "#7c6f64"
                echoMode: TextInput.Password
                focus: root.isTargetScreen
                color: root.darkInk
                font.family: root.pixelFont
                font.pixelSize: 14
                font.bold: true

                background: Rectangle {
                    color: root.cream
                    border.width: 2
                    border.color: passwordInput.activeFocus
                        ? (config.stringValue("accentColor") || "#fabd2f")
                        : root.darkInk
                }

                Keys.onReturnPressed: doLogin()
                Keys.onEnterPressed: doLogin()
            }

            // Login Button
            Controls.Button {
                id: loginButton
                Layout.fillWidth: true
                implicitHeight: 34
                text: "Log In"
                onClicked: doLogin()

                contentItem: Text {
                    text: parent.text
                    color: root.darkInk
                    font.family: root.pixelFont
                    font.pixelSize: 14
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                background: Rectangle {
                    color: (loginButton.down || loginButton.hovered || loginButton.activeFocus)
                        ? (config.stringValue("accentPressedColor") || "#d79921")
                        : (config.stringValue("accentColor") || "#fabd2f")
                    border.color: root.darkInk
                    border.width: 2
                }
            }

            // Error Message
            Text {
                Layout.fillWidth: true
                visible: root.errorMessage !== ""
                text: root.errorMessage
                color: config.stringValue("errorColor") || "#fb4934"
                font.family: root.pixelFont
                font.pixelSize: 13
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }

            // Session Picker & Power Controls
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Controls.ComboBox {
                    id: sessionSelector
                    Layout.fillWidth: true
                    implicitHeight: 32
                    model: sessionModel
                    textRole: "name"
                    currentIndex: root.sessionIndex
                    onActivated: index => root.sessionIndex = index

                    contentItem: Text {
                        leftPadding: 10
                        text: sessionSelector.displayText
                        color: root.darkInk
                        font.family: root.pixelFont
                        font.pixelSize: 13
                        font.bold: true
                        verticalAlignment: Text.AlignVCenter
                    }

                    background: Rectangle {
                        color: root.cream
                        border.color: root.darkInk
                        border.width: 2
                    }
                }

                Controls.Button {
                    implicitWidth: 34
                    implicitHeight: 32
                    text: "⏻"
                    visible: sddm.canPowerOff
                    onClicked: sddm.powerOff()

                    contentItem: Text {
                        text: parent.text
                        color: root.darkInk
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    background: Rectangle {
                        color: root.cream
                        border.color: root.darkInk
                        border.width: 2
                    }
                }

                Controls.Button {
                    implicitWidth: 34
                    implicitHeight: 32
                    text: "↻"
                    visible: sddm.canReboot
                    onClicked: sddm.reboot()

                    contentItem: Text {
                        text: parent.text
                        color: root.darkInk
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    background: Rectangle {
                        color: root.cream
                        border.color: root.darkInk
                        border.width: 2
                    }
                }
            }
        }
    }

    function doLogin() {
        var user = userModel.data(userModel.index(userSelector.currentIndex, 0), Qt.UserRole + 1)
                || userSelector.currentText
        sddm.login(user, passwordInput.text, sessionSelector.currentIndex)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.errorMessage = "Incorrect password"
            passwordInput.text = ""
            if (root.isTargetScreen) passwordInput.forceActiveFocus()
        }
        function onLoginSucceeded() {
            root.errorMessage = ""
        }
    }

    // SDDM assigns the view's screen after the QML loads, so isTargetScreen
    // only becomes true later — grab focus then.
    onIsTargetScreenChanged: if (isTargetScreen) passwordInput.forceActiveFocus()

    Component.onCompleted: {
        if (root.isTargetScreen) passwordInput.forceActiveFocus()
    }
}
