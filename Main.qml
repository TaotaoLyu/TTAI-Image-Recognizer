pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Dialogs
import QtQuick.Effects
import QtQuick.Layouts

Window {
    id: root

    width: 1120
    height: 720
    minimumWidth: 940
    minimumHeight: 620
    visible: true
    color: "transparent"
    title: qsTr("TTAI 图片识别")
    flags: Qt.Window | Qt.FramelessWindowHint

    property bool welcomeActive: true
    property bool booted: false
    property bool recognizing: false
    property bool resultReady: false
    property bool imageLoaded: false
    property url selectedImage: ""
    property string resultText: qsTr("尚未选择图片")
    property string probabilityText: qsTr("0.00%")
    property real probabilityValue: 0.0
    property bool windowActionActive: false
    property string windowAction: ""
    required property var imageRecognizer
    required property var windowController

    function loadImage(source) {
        if (!source)
            return;
        selectedImage = source;
        imageLoaded = true;
        resultReady = false;
        recognizing = true;
        resultText = qsTr("识别中...");
        probabilityText = qsTr("计算中");
        probabilityValue = 0.0;
        recognitionTimer.restart();
    }

    function applyRecognitionResult(result) {
        var probability = Number(result.probability);

        if (isNaN(probability))
            probability = 0.0;

        probability = Math.max(0.0, Math.min(1.0, probability));

        resultText = result.content;
        probabilityValue = probability;
        probabilityText = (probability * 100).toFixed(2) + "%";
    }

    function requestMinimizeAnimation() {
        if (windowActionActive)
            return;
        windowAction = "minimize";
        windowActionActive = true;
        windowActionTimer.restart();
    }

    function requestCloseAnimation() {
        if (windowActionActive)
            return;
        windowAction = "close";
        windowActionActive = true;
        windowActionTimer.restart();
    }

    Component.onCompleted: booted = true

    onVisibilityChanged: {
        if (visibility !== Window.Minimized && windowAction === "minimize") {
            windowActionActive = false;
            windowAction = "";
        }
    }

    Timer {
        id: windowActionTimer
        interval: 190
        repeat: false
        onTriggered: {
            if (root.windowAction === "minimize") {
                root.windowController.minimizeAfterAnimation();
                return;
            }

            if (root.windowAction === "close")
                root.windowController.closeAfterAnimation();
        }
    }

    Timer {
        id: recognitionTimer
        interval: 720
        repeat: false
        onTriggered: {
            var recognition = root.imageRecognizer.recognize(root.selectedImage);

            root.recognizing = false;
            root.resultReady = true;
            root.applyRecognitionResult(recognition);
        }
    }

    FileDialog {
        id: imageDialog
        title: qsTr("选择图片")
        nameFilters: [qsTr("图片文件 (*.png *.jpg *.jpeg *.bmp *.gif *.webp)"), qsTr("所有文件 (*)")]
        onAccepted: root.loadImage(selectedFile)
    }

    component WindowButton: Rectangle {
        id: windowButton

        property string symbol: ""
        signal triggered

        width: 34
        height: 34
        radius: 17
        color: "transparent"

        Text {
            anchors.centerIn: parent
            text: windowButton.symbol
            color: "#3B4753"
            font.pixelSize: 23
            font.family: "Arial"
        }

        MouseArea {
            id: buttonMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: windowButton.triggered()
        }
    }

    component PlusButton: Rectangle {
        id: plusButton

        signal triggered

        width: 82
        height: 82
        radius: 41
        color: plusMouse.containsMouse ? "#FFFFFF" : "#F9FCFF"
        border.width: 1
        border.color: plusMouse.containsMouse ? "#9BB7FF" : "#D8E3EC"
        scale: plusMouse.containsMouse ? 1.06 : 1.0

        Behavior on color {
            ColorAnimation {
                duration: 180
            }
        }

        Behavior on border.color {
            ColorAnimation {
                duration: 180
            }
        }

        Behavior on scale {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }

        Item {
            anchors.centerIn: parent
            width: 28
            height: 28

            Rectangle {
                anchors.centerIn: parent
                width: 23
                height: 2
                radius: 1
                color: "#5373E7"
            }

            Rectangle {
                anchors.centerIn: parent
                width: 2
                height: 23
                radius: 1
                color: "#5373E7"
            }
        }

        MouseArea {
            id: plusMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: plusButton.triggered()
        }
    }

    Rectangle {
        id: shell
        anchors.fill: parent
        anchors.margins: 10
        radius: 30
        color: "transparent"
        clip: false
        opacity: root.windowActionActive ? 0 : 1
        scale: root.windowActionActive ? (root.windowAction === "minimize" ? 0.92 : 0.96) : 1
        transformOrigin: Item.Center

        Behavior on opacity {
            NumberAnimation {
                duration: 180
                easing.type: Easing.InOutCubic
            }
        }

        Behavior on scale {
            NumberAnimation {
                duration: 180
                easing.type: Easing.InOutCubic
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: shell.radius
            opacity: root.welcomeActive ? 1 : 0
            gradient: Gradient {
                GradientStop {
                    position: 0.0
                    color: "#F6FAFD"
                }
                GradientStop {
                    position: 0.52
                    color: "#EEF8F5"
                }
                GradientStop {
                    position: 1.0
                    color: "#FFF7F1"
                }
            }

            Behavior on opacity {
                NumberAnimation {
                    duration: 300
                    easing.type: Easing.OutCubic
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: shell.radius
            color: "#F6FAFD"
            opacity: root.welcomeActive ? 0 : 1

            Behavior on opacity {
                NumberAnimation {
                    duration: 300
                    easing.type: Easing.OutCubic
                }
            }
        }

        Rectangle {
            id: titleBar
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 56
            color: "transparent"

            MouseArea {
                anchors.left: parent.left
                anchors.right: windowControls.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                acceptedButtons: Qt.LeftButton
                onPressed: root.startSystemMove()
            }

            Row {
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("TTAI")
                    color: "#1F2A36"
                    font.pixelSize: 17
                    font.weight: Font.DemiBold
                }
            }

            Row {
                id: windowControls
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6

                WindowButton {
                    symbol: "-"
                    onTriggered: root.requestMinimizeAnimation()
                }

                WindowButton {
                    symbol: "×"
                    onTriggered: root.requestCloseAnimation()
                }
            }
        }

        Item {
            id: content
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: titleBar.bottom
            anchors.bottom: parent.bottom

            Item {
                id: welcomePage
                anchors.fill: parent
                visible: opacity > 0.01
                opacity: root.welcomeActive ? 1 : 0
                scale: root.welcomeActive ? 1 : 0.985

                Behavior on opacity {
                    NumberAnimation {
                        duration: 420
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on scale {
                    NumberAnimation {
                        duration: 420
                        easing.type: Easing.OutCubic
                    }
                }

                Column {
                    id: welcomeContent
                    width: Math.min(parent.width - 96, 720)
                    x: (parent.width - width) / 2
                    spacing: 30
                    opacity: root.booted ? 1 : 0
                    y: root.booted ? (parent.height - height) / 2 : (parent.height - height) / 2 + 24

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 520
                            easing.type: Easing.OutCubic
                        }
                    }

                    Behavior on y {
                        NumberAnimation {
                            duration: 520
                            easing.type: Easing.OutCubic
                        }
                    }

                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: qsTr("欢迎来到TTAI的图片识别")
                        color: "#17202A"
                        font.pixelSize: 42
                        font.weight: Font.DemiBold
                        wrapMode: Text.WordWrap
                    }

                    Rectangle {
                        id: enterButton
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 176
                        height: 54
                        radius: 27
                        color: enterMouse.containsMouse ? "#465FE8" : "#5871F1"
                        scale: enterMouse.containsMouse ? 1.035 : 1.0

                        Behavior on color {
                            ColorAnimation {
                                duration: 180
                            }
                        }

                        Behavior on scale {
                            NumberAnimation {
                                duration: 180
                                easing.type: Easing.OutCubic
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: qsTr("点击进入")
                            color: "#FFFFFF"
                            font.pixelSize: 18
                            font.weight: Font.DemiBold
                        }

                        MouseArea {
                            id: enterMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.welcomeActive = false
                        }
                    }
                }
            }

            Item {
                id: mainPage
                anchors.fill: parent
                visible: opacity > 0.01
                opacity: root.welcomeActive ? 0 : 1
                y: root.welcomeActive ? 18 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 460
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on y {
                    NumberAnimation {
                        duration: 460
                        easing.type: Easing.OutCubic
                    }
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 34
                    spacing: 22

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 16

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            Text {
                                text: qsTr("图片识别工作台")
                                color: "#1B2632"
                                font.pixelSize: 28
                                font.weight: Font.DemiBold
                            }

                            Text {
                                text: qsTr("本地图片预览与识别")
                                color: "#7A8794"
                                font.pixelSize: 14
                            }
                        }

                        Rectangle {
                            Layout.preferredWidth: 132
                            Layout.preferredHeight: 38
                            radius: 19
                            color: root.resultReady ? "#E9F8F2" : "#EEF3FA"
                            border.width: 1
                            border.color: root.resultReady ? "#B9E7D3" : "#D9E5F0"

                            Text {
                                anchors.centerIn: parent
                                text: root.resultReady ? qsTr("识别完成") : (root.recognizing ? qsTr("识别中") : qsTr("待识别"))
                                color: root.resultReady ? "#21845F" : "#647386"
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 24

                        Item {
                            id: imageWrap
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.preferredWidth: 620

                            Rectangle {
                                id: imagePanel
                                anchors.fill: parent
                                radius: 28
                                color: root.imageLoaded ? "#FBFDFF" : "#EDF5F8"
                                border.width: 1
                                border.color: imageDrop.dragActive ? "#7DA0FF" : "#DDE8EF"
                                clip: true

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 220
                                    }
                                }

                                Behavior on border.color {
                                    ColorAnimation {
                                        duration: 220
                                    }
                                }

                                Image {
                                    id: previewImage
                                    anchors.fill: parent
                                    anchors.margins: 28
                                    source: root.selectedImage
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                    mipmap: true
                                    asynchronous: true
                                    opacity: root.imageLoaded ? 1 : 0
                                    layer.enabled: root.imageLoaded
                                    layer.effect: MultiEffect {
                                        blurEnabled: true
                                        blurMax: 30
                                        blur: root.imageLoaded && imageHover.hovered ? 0.36 : 0.0

                                        Behavior on blur {
                                            NumberAnimation {
                                                duration: 220
                                                easing.type: Easing.OutCubic
                                            }
                                        }
                                    }

                                    Behavior on opacity {
                                        NumberAnimation {
                                            duration: 260
                                            easing.type: Easing.OutCubic
                                        }
                                    }
                                }

                                Column {
                                    z: 3
                                    anchors.centerIn: parent
                                    spacing: 16
                                    visible: !root.imageLoaded
                                    opacity: root.imageLoaded ? 0 : 1

                                    PlusButton {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        onTriggered: imageDialog.open()
                                    }

                                    Text {
                                        width: 280
                                        horizontalAlignment: Text.AlignHCenter
                                        text: qsTr("拖入图片或点击添加")
                                        color: "#7E8B98"
                                        font.pixelSize: 16
                                    }
                                }

                                Item {
                                    id: imageHitbox
                                    z: 3
                                    width: previewImage.paintedWidth
                                    height: previewImage.paintedHeight
                                    anchors.centerIn: previewImage
                                    visible: root.imageLoaded

                                    HoverHandler {
                                        id: imageHover
                                    }

                                    PlusButton {
                                        anchors.centerIn: parent
                                        opacity: imageHover.hovered ? 1 : 0
                                        scale: opacity > 0 ? 0.9 : 0.78
                                        visible: opacity > 0.01
                                        onTriggered: imageDialog.open()

                                        Behavior on opacity {
                                            NumberAnimation {
                                                duration: 180
                                                easing.type: Easing.OutCubic
                                            }
                                        }

                                        Behavior on scale {
                                            NumberAnimation {
                                                duration: 180
                                                easing.type: Easing.OutCubic
                                            }
                                        }
                                    }
                                }

                                DropArea {
                                    id: imageDrop
                                    z: 1
                                    anchors.fill: parent
                                    property bool dragActive: false

                                    onEntered: function (drag) {
                                        dragActive = true;
                                        drag.accepted = true;
                                    }

                                    onExited: dragActive = false

                                    onDropped: function (drop) {
                                        dragActive = false;
                                        if (drop.hasUrls && drop.urls.length > 0) {
                                            root.loadImage(drop.urls[0]);
                                            drop.acceptProposedAction();
                                        }
                                    }
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.preferredWidth: 350
                            Layout.fillHeight: true
                            spacing: 22

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: 24
                                color: "#FFFFFF"
                                border.width: 1
                                border.color: "#E3EBF2"

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 26
                                    spacing: 18

                                    Text {
                                        text: qsTr("识别内容")
                                        color: "#667586"
                                        font.pixelSize: 15
                                        font.weight: Font.DemiBold
                                    }

                                    Item {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true

                                        Text {
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: root.resultText
                                            color: root.recognizing ? "#5E6B78" : "#17202A"
                                            font.pixelSize: root.resultReady ? 28 : 22
                                            font.weight: Font.DemiBold
                                            wrapMode: Text.WordWrap
                                            horizontalAlignment: Text.AlignHCenter
                                        }
                                    }

                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 40
                                        radius: 20
                                        color: "#F4F8FB"

                                        Text {
                                            anchors.centerIn: parent
                                            text: root.imageLoaded ? qsTr("模拟识别结果") : qsTr("等待图片输入")
                                            color: "#7D8B99"
                                            font.pixelSize: 13
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: 24
                                color: "#FFFFFF"
                                border.width: 1
                                border.color: "#E3EBF2"

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 26
                                    spacing: 18

                                    Text {
                                        text: qsTr("置信概率")
                                        color: "#667586"
                                        font.pixelSize: 15
                                        font.weight: Font.DemiBold
                                    }

                                    Item {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true

                                        Text {
                                            anchors.centerIn: parent
                                            text: root.probabilityText
                                            color: root.resultReady ? "#21845F" : "#647386"
                                            font.pixelSize: root.resultReady ? 44 : 26
                                            font.weight: Font.DemiBold
                                        }
                                    }

                                    Rectangle {
                                        id: probabilityTrack
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 12
                                        radius: 6
                                        color: "#ECF1F5"
                                        clip: true

                                        Rectangle {
                                            height: parent.height
                                            radius: parent.radius
                                            width: parent.width * (root.resultReady ? root.probabilityValue : 0)
                                            gradient: Gradient {
                                                orientation: Gradient.Horizontal
                                                GradientStop {
                                                    position: 0.0
                                                    color: "#6BD2C2"
                                                }
                                                GradientStop {
                                                    position: 1.0
                                                    color: "#5871F1"
                                                }
                                            }

                                            Behavior on width {
                                                NumberAnimation {
                                                    duration: 620
                                                    easing.type: Easing.OutCubic
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: shell.radius
            color: "transparent"
            border.width: 1
            border.color: "#E5EEF5"
            z: 100
        }
    }
}
