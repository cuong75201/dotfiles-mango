//@ pragma UseQApplication

import Quickshell
import Quickshell.Services.Notifications
import "bar"
import "bar/components"

ShellRoot {
    NotificationServer {
        id: notificationServer
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: false
        actionsSupported: true
        imageSupported: true

        onNotification: notification => {
            notification.tracked = true
            notificationToast.showNotification(notification)
        }
    }

    Bar {
        id: bar
        notificationServer: notificationServer
    }

    NotificationToast {
        id: notificationToast
        onActivated: bar.openSettings()
    }

    MinimizedWindows {}
}
