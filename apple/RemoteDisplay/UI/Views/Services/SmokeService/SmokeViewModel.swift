//
//  SmokeViewModel.swift
//  RemoteDisplay
//
//  Created by Júlio Flores on 27/11/2026.
//

#if DEBUG
import Observation

@Observable
final class SmokeViewModel: @unchecked Sendable {
	var simulateSearchFailure = false {
		didSet {
			self.applyToSmokeService { smokeService in
				smokeService.simulateSearchFailure = self.simulateSearchFailure
			}
		}
	}
	var simulateConnectionFailure = false {
		didSet {
			self.applyToSmokeService { smokeService in
				smokeService.simulateConnectionFailure = self.simulateConnectionFailure
			}
		}
	}
	var simulateDisconnectionFailure = false {
		didSet {
			self.applyToSmokeService { smokeService in
				smokeService.simulateDisconnectionFailure = self.simulateDisconnectionFailure
			}
		}
	}

	private var serviceController: ServiceController?

	func setServiceController(_ serviceController: ServiceController?) {
		self.serviceController = serviceController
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
