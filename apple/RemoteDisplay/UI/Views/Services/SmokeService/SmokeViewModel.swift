//
//  SmokeViewModel.swift
//  RemoteDisplay
//
//  Created by Júlio Flores on 27/11/2026.
//

#if DEBUG
import Observation

@MainActor @Observable
final class SmokeViewModel: Sendable {
	var simulateSearchFailure = false {
		didSet {
			self.applyToSmokeService { smokeService in
				smokeService.simulateSearchFailure = await self.simulateSearchFailure
			}
		}
	}
	var simulateConnectionFailure = false {
		didSet {
			self.applyToSmokeService { smokeService in
				smokeService.simulateConnectionFailure = await self.simulateConnectionFailure
			}
		}
	}
	var simulateDisconnectionFailure = false {
		didSet {
			self.applyToSmokeService { smokeService in
				smokeService.simulateDisconnectionFailure = await self.simulateDisconnectionFailure
			}
		}
	}

	var containsSmokeService: Bool {
		self.serviceController?.builtIn.contains { entry in
			entry.value is Services.SmokeService
		} ?? false
	}

	private var serviceController: ServiceController?

	func setServiceController(_ serviceController: ServiceController?) {
		self.serviceController = serviceController

		guard let serviceController else {
			self.simulateSearchFailure = false
			self.simulateConnectionFailure = false
			self.simulateDisconnectionFailure = false

			return
		}

		Task { @ServiceActor in
			var simulateSearchFailure = true
			var simulateConnectionFailure = true
			var simulateDisconnectionFailure = true

			for service in serviceController.builtIn.values {
				if let smokeService = service as? Services.SmokeService {
					simulateSearchFailure = simulateSearchFailure && smokeService.simulateSearchFailure
					simulateConnectionFailure = simulateConnectionFailure && smokeService.simulateConnectionFailure
					simulateDisconnectionFailure = simulateDisconnectionFailure && smokeService.simulateDisconnectionFailure
				}
			}

			await MainActor.run {
				self.simulateSearchFailure = simulateSearchFailure
				self.simulateConnectionFailure = simulateConnectionFailure
				self.simulateDisconnectionFailure = simulateDisconnectionFailure
			}
		}
	}

	private func applyToSmokeService(routine: @escaping @ServiceActor (Services.SmokeService) async -> Void) {
		guard let serviceController else {
			return
		}

		Task {
			for service in serviceController.builtIn.values {
				if let smokeService = service as? Services.SmokeService {
					await routine(smokeService)
				}
			}
		}
	}
}
#endif
