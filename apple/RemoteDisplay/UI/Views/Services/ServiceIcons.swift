//
//  ServiceIcons.swift
//  RemoteDisplay
//
//  Created by Júlio Flores on 27/09/2026.
//

import SwiftUI

extension Services {
	@ServiceActor
	protocol ServiceWithIcon: Services.Service {
		var icon: Image { get }
	}
}

extension Services.Status {
	var transientColor: Color? {
		switch self {
			case .searching:
				Color.Service.unavailable
			case .connecting:
				Color.Service.unavailable
			case .disconnecting:
				Color.Service.connected
			default:
				nil
		}
	}

	var finalColor: Color {
		switch self {
			case .unavailable, .disconnecting, .disconnected:
				Color.Service.unavailable
			case .searching, .available:
				Color.Service.available
			case .connecting, .connected:
				Color.Service.connected
			case .failure:
				Color.Service.failed
		}
	}
}

#if DEBUG
extension Services.SmokeService: Services.ServiceWithIcon {
	var icon: Image {
		.Service.smoke
	}
}

extension Services.PreviewService: Services.ServiceWithIcon {
}
#endif
