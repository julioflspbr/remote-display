//
//  ServicesViewModel.swift
//  RemoteDisplay
//
//  Created by Júlio Flores on 26/09/2026.
//

import os.log
import SwiftUI

@Observable @MainActor
final class ServicesViewModel {
	private nonisolated static let logger = Logger(subsystem: "UI", category: "ServicesViewModel")

	struct DisplayService: Identifiable {
		let id: String
		let icon: Image
		let status: Services.Status
	}

	private var _services: [String: DisplayService] = [:]
	private var serviceController: ServiceController?
	var services: [DisplayService] {
		Array(_services.values)
	}

	func setServiceController(_ controller: ServiceController?) async throws {
		self.serviceController = controller
		guard let controller else {
			Self.logger.log("\(#function) - removing service controller controller")
			return
		}

		_services = await ServiceActor.run { @Sendable in
			let services: [DisplayService] = controller.builtIn.values.compactMap{ service in
				guard let service = service as? any Services.ServiceWithIcon else {
					return nil
				}
				return ServicesViewModel.DisplayService(
					id: service.id,
					icon: service.icon,
					status: service.status
				)
			}
			return Dictionary(uniqueKeysWithValues: zip(services.map(\.id), services))
		}
		Self.logger.log("\(#function) - setting service controller with services \(self._services.keys)")

		await controller.setDelegate(self)
		try await controller.autoConnect()
	}

	func callToAction(for service: DisplayService) async throws {
		Self.logger.log("\(#function) - service: \(service.id), status: \(service.status)")
		switch service.status {
			case .available, .disconnected:
				try await self.serviceController?.connect(toServiceWithID: service.id)
			case .connected:
				try await self.serviceController?.disconnect()
			case .failure(let error):
				throw error
			default:
				break
		}
	}
}

extension ServicesViewModel: Services.ServiceDelegate {
	func serviceDidUpdateStatus(_ service: any Services.Service) {
		guard let service = service as? any Services.ServiceWithIcon else {
			Self.logger.warning("\(#function) - not updating the UI because the service \(service.id) does not carry an icon")
			return
		}

		Self.logger.log("\(#function) - updating layout for service \(service.id)")
		Task { @MainActor in
			await _services[service.id] = DisplayService(
				id: service.id,
				icon: service.icon,
				status: service.status
			)
		}
	}
}
