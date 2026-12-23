import QtQuick
import Qt.labs.folderlistmodel

Item {
    id: indexRoot

    required property url folder
    property var subfolders: []
    property var images: []

    function collect(model, result) {
        for (let i = 0; i < model.count; ++i) {
            const name = model.get(i, "fileName")
            if (!model.get(i, "fileIsDir") && /\.(jpe?g|png|webp|gif)$/i.test(name)) {
                result.push({
                    name: name,
                    path: model.get(i, "filePath")
                })
            }
        }
    }

    function rebuild() {
        const files = []
        collect(rootFolder, files)
        for (let i = 0; i < childrenModels.count; ++i) {
            const model = childrenModels.objectAt(i)
            if (model)
                collect(model, files)
        }
        images = files
    }

    function updateFolders() {
        const folders = []
        for (let i = 0; i < rootFolder.count; ++i) {
            if (rootFolder.get(i, "fileIsDir"))
                folders.push(rootFolder.get(i, "fileUrl"))
        }
        subfolders = folders
        Qt.callLater(rebuild)
    }

    FolderListModel {
        id: rootFolder
        folder: indexRoot.folder
        showDotAndDotDot: false
        onStatusChanged: {
            if (status === FolderListModel.Ready)
                Qt.callLater(indexRoot.updateFolders)
        }
        onCountChanged: Qt.callLater(indexRoot.updateFolders)
    }

    Instantiator {
        id: childrenModels
        model: indexRoot.subfolders

        delegate: FolderListModel {
            required property url modelData
            folder: modelData
            showDirs: false
            onStatusChanged: {
                if (status === FolderListModel.Ready)
                    Qt.callLater(indexRoot.rebuild)
            }
            onCountChanged: Qt.callLater(indexRoot.rebuild)
        }
    }
}
