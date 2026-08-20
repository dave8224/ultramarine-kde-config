import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    readonly property bool isVertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

    Layout.minimumWidth: rect.width
    Layout.preferredWidth: rect.width
    Layout.maximumWidth: rect.width

    Layout.minimumHeight: rect.height
    Layout.preferredHeight: rect.height
    Layout.maximumHeight: rect.height

    preferredRepresentation: compactRepresentation

    Plasmoid.status: Plasmoid.containment.corona.editMode ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.HiddenStatus

    Rectangle {
        id: rect
        color: Kirigami.Theme.highlightColor
        radius: Kirigami.Units.cornerRadius
        opacity: 0.7

        height: root.isVertical ? 12 : (root.parent?.height || 0)
        width: root.isVertical ? (root.parent?.width || 0) : 12
    }
}
