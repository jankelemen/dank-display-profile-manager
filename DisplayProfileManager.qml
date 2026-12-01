import QtQuick
import Quickshell
import qs.Common
import qs.Modules.Plugins
import qs.Widgets
import qs.DCommon.Widgets

PluginComponent {
    id: root

    readonly property bool abbreviateProfileNames: pluginData ? pluginData.abbreviateProfileNames === true : false
    readonly property var profiles: DisplayProfileService.profiles
    readonly property bool autoEnabled: DisplayProfileService.autoEnabled
    readonly property string activeProfileName: DisplayProfileService.activeProfileName
    readonly property var activeProfile: {
        const profile = root.profiles.find((p) => {
            return p.name === root.activeProfileName;
        });
        return profile || null;
    }

    function setProfile(profile) {
        if (!profile)
            return ;

        DisplayProfileService.setProfile(profile.name);
    }

    function cycleProfile() {
        const nextName = DisplayProfileService.nextProfileName();
        if (nextName.length === 0)
            return ;

        const profile = root.profiles.find((p) => {
            return p.name === nextName;
        });
        if (profile)
            root.setProfile(profile);

    }

    function displayName() {
        if (root.autoEnabled)
            return "Auto";

        return root.activeProfileName.length > 0 ? root.activeProfileName : "No profile";
    }

    function barProfileText() {
        if (!root.abbreviateProfileNames)
            return root.displayName();

        if (root.autoEnabled)
            return "A";

        if (root.activeProfileName.length === 0)
            return "N";

        return root.activeProfileName.split(/[\s_-]+/).filter((word) => {
            return word.length > 0;
        }).map((word) => {
            return word.charAt(0).toUpperCase();
        }).join("");
    }

    function detailText() {
        if (DisplayProfileService.lastError.length > 0)
            return DisplayProfileService.lastError;
        if (root.autoEnabled)
            return "Auto profile selection is on";

        return root.activeProfile ? DisplayProfileService.outputsLabel(root.activeProfile) : "Waiting for profiles";
    }

    layerNamespacePlugin: "displayProfileManager"
    pillRightClickAction: function() {
        root.cycleProfile();
    }
    popoutWidth: 420

    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingXS
            anchors.verticalCenter: parent.verticalCenter

            DIcon {
                name: DisplayProfileService.lastError.length > 0 ? "warning" : "desktop_windows"
                color: DisplayProfileService.lastError.length > 0 ? Theme.error : Theme.surfaceText
                size: Theme.iconSize - 6
                anchors.verticalCenter: parent.verticalCenter
            }

            StyledText {
                text: root.barProfileText()
                color: DisplayProfileService.lastError.length > 0 ? Theme.error : Theme.surfaceText
                font.pixelSize: Theme.fontSizeSmall
                elide: Text.ElideRight
                maximumLineCount: 1
                anchors.verticalCenter: parent.verticalCenter
            }

        }

    }

    verticalBarPill: Component {
        Column {
            spacing: Theme.spacingXS

            DIcon {
                name: DisplayProfileService.lastError.length > 0 ? "warning" : "desktop_windows"
                color: DisplayProfileService.lastError.length > 0 ? Theme.error : Theme.surfaceText
                size: Theme.iconSize - 6
                anchors.horizontalCenter: parent.horizontalCenter
            }

            StyledText {
                text: root.barProfileText()
                color: DisplayProfileService.lastError.length > 0 ? Theme.error : Theme.surfaceText
                font.pixelSize: Theme.fontSizeSmall
                elide: Text.ElideRight
                maximumLineCount: 1
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                anchors.horizontalCenter: parent.horizontalCenter
            }

        }

    }

    popoutContent: Component {
        PopoutComponent {
            id: popout

            spacing: Theme.spacingM

            Row {
                width: parent.width - Theme.spacingL * 2
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Theme.spacingM

                DIcon {
                    name: DisplayProfileService.lastError.length > 0 ? "warning" : "desktop_windows"
                    size: Theme.iconSizeLarge
                    color: DisplayProfileService.lastError.length > 0 ? Theme.error : Theme.primary
                    anchors.verticalCenter: parent.verticalCenter
                }

                Column {
                    spacing: Theme.spacingXS
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - Theme.iconSizeLarge - closeButton.width - Theme.spacingM * 2

                    StyledText {
                        text: root.displayName()
                        font.pixelSize: Theme.fontSizeLarge
                        font.weight: Font.Bold
                        color: DisplayProfileService.lastError.length > 0 ? Theme.error : Theme.surfaceText
                        elide: Text.ElideRight
                        maximumLineCount: 1
                        width: parent.width
                    }

                    StyledText {
                        text: root.detailText()
                        font.pixelSize: Theme.fontSizeSmall
                        color: DisplayProfileService.lastError.length > 0 ? Theme.error : Theme.surfaceTextMedium
                        elide: Text.ElideRight
                        maximumLineCount: 1
                        width: parent.width
                    }

                }

                DActionButton {
                    id: closeButton

                    iconName: "close"
                    buttonSize: Theme.iconSizeLarge
                    tooltipText: "Close"
                    anchors.verticalCenter: parent.verticalCenter
                    onClicked: {
                        if (popout.closePopout)
                            popout.closePopout();
                    }
                }

            }

            Column {
                width: parent.width - Theme.spacingL * 2
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Theme.spacingS

                StyledRect {
                    width: parent.width
                    height: autoSelectionContent.implicitHeight + Theme.spacingM * 2
                    radius: Theme.cornerRadius
                    color: Theme.surfaceContainerHigh
                    visible: root.autoEnabled

                    Row {
                        id: autoSelectionContent

                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.leftMargin: Theme.spacingM
                        anchors.rightMargin: Theme.spacingM
                        spacing: Theme.spacingM

                        DIcon {
                            name: "auto_mode"
                            color: Theme.primary
                            size: Theme.iconSize
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Column {
                            width: parent.width - Theme.iconSize - Theme.spacingM
                            spacing: Theme.spacingXS
                            anchors.verticalCenter: parent.verticalCenter

                            StyledText {
                                text: "Auto profile selection is on"
                                font.pixelSize: Theme.fontSizeMedium
                                font.weight: Font.Bold
                                color: Theme.surfaceText
                                width: parent.width
                                elide: Text.ElideRight
                                maximumLineCount: 1
                            }

                            StyledText {
                                text: "Profiles can't be selected"
                                font.pixelSize: Theme.fontSizeSmall
                                color: Theme.surfaceTextMedium
                                width: parent.width
                                elide: Text.ElideRight
                                maximumLineCount: 1
                            }

                        }

                    }

                }

                Repeater {
                    model: root.autoEnabled ? [] : root.profiles

                    delegate: StyledRect {
                        id: profileRow

                        required property var modelData

                        width: parent.width
                        height: profileContent.implicitHeight + Theme.spacingM * 2
                        radius: Theme.cornerRadius
                        color: {
                            if (profileRow.modelData.active)
                                return Theme.withAlpha(Theme.primary, 0.16);

                            if (rowArea.containsMouse)
                                return Theme.nestedSurface;

                            return Theme.surfaceContainerHigh;
                        }
                        border.width: profileRow.modelData.active ? 1 : 0
                        border.color: profileRow.modelData.active ? Theme.primary : "transparent"

                        Row {
                            id: profileContent

                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: Theme.spacingM
                            anchors.rightMargin: Theme.spacingM
                            spacing: Theme.spacingM

                            DIcon {
                                name: profileRow.modelData.active ? "check_circle" : "settings_input_hdmi"
                                color: profileRow.modelData.active ? Theme.primary : Theme.surfaceTextMedium
                                size: Theme.iconSize
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Column {
                                width: parent.width - Theme.iconSize - Theme.spacingM
                                spacing: Theme.spacingXS
                                anchors.verticalCenter: parent.verticalCenter

                                StyledText {
                                    text: profileRow.modelData.name
                                    font.pixelSize: Theme.fontSizeMedium
                                    font.weight: profileRow.modelData.active ? Font.Bold : Font.Medium
                                    color: Theme.surfaceText
                                    elide: Text.ElideRight
                                    maximumLineCount: 1
                                    width: parent.width
                                }

                                StyledText {
                                    text: DisplayProfileService.outputsLabel(profileRow.modelData)
                                    font.pixelSize: Theme.fontSizeSmall
                                    color: Theme.surfaceTextMedium
                                    elide: Text.ElideRight
                                    maximumLineCount: 1
                                    width: parent.width
                                }

                            }

                        }

                        MouseArea {
                            id: rowArea

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            enabled: !DisplayProfileService.busy
                            onClicked: root.setProfile(profileRow.modelData)
                        }

                    }

                }

                StyledRect {
                    width: parent.width
                    height: emptyProfilesText.implicitHeight + Theme.spacingM * 2
                    radius: Theme.cornerRadius
                    color: Theme.surfaceContainerHigh
                    visible: !root.autoEnabled && root.profiles.length === 0

                    StyledText {
                        id: emptyProfilesText

                        anchors.centerIn: parent
                        width: parent.width - Theme.spacingL * 2
                        text: DisplayProfileService.lastError.length > 0 ? DisplayProfileService.lastError : "No display profiles found"
                        color: DisplayProfileService.lastError.length > 0 ? Theme.error : Theme.surfaceTextMedium
                        font.pixelSize: Theme.fontSizeSmall
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        elide: Text.ElideRight
                        maximumLineCount: 2
                    }

                }

            }

            Row {
                width: parent.width - Theme.spacingL * 2
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Theme.spacingS

                DButton {
                    text: DisplayProfileService.applying ? "Applying" : (root.autoEnabled ? "Disable auto" : "Enable auto")
                    iconName: "toggle_off"
                    enabled: !DisplayProfileService.busy
                    onClicked: DisplayProfileService.toggleAuto()
                }

            }

            Item {
                width: 1
                height: Theme.spacingXS
            }

        }

    }

}
