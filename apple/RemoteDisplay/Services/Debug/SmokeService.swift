//
//  Simulator.swift
//  RemoteDisplay
//
//  Created by Júlio Flores on 12/09/2026.
//

#if DEBUG

import os.log
import Foundation

extension Services {
	@ServiceActor
	final class SmokeService {
		private static let logger = Logger(subsystem: "Services", category: "SmokeService")

		let id: String

		@Persist(key: "services.simulator.failSearch")
		var simulateSearchFailure = false
		@Persist(key: "services.simulator.failConnection")
		var simulateConnectionFailure = false
		@Persist(key: "services.simulator.failDisconnection")
		var simulateDisconnectionFailure = false

		private weak var delegate: ServiceDelegate?

		private(set) var status: Services.Status = .unavailable {
			didSet {
				self.delegate?.serviceDidUpdateStatus(self)
				Self.logger.log("\(#function) - new status for \(self.id): \(self.status)")
			}
		}

		init(name: String) {
			self.id = name
		}

		private func simulateWork() async throws {
			let workPeriod: Int = .random(in: 0...Specs.maxConnectionTime)
			Self.logger.info("\(#function) - \(self.id) simulating work for \(workPeriod) seconds")
			try await Task.sleep(for: .seconds(workPeriod))
		}
	}
}

extension Services.SmokeService: Services.Service {
	func search() async throws {
		guard self.status == .unavailable else {
			Self.logger.warning("\(#function) - no need to search the service \(self.id) because it is \(self.status)")
			return
		}
		do {
			self.status = .searching
			try await withTimeout(Specs.timeoutLimit) { @ServiceActor @Sendable in
				Self.logger.log("\(#function) - \(self.id) starting search process simulation")
				try await self.simulateWork()
				if self.simulateSearchFailure {
					Self.logger.log("\(#function) - \(self.id) simulating search failure")
					throw SimulationError(message: .debug.simulationServiceSearchFailure)
				}
				Self.logger.log("\(#function) - \(self.id) ending search process simulation")
			}
			self.status = .available
		} catch is TimeoutError {
			self.status = .unavailable
		} catch {
			self.status = .failure(error)
			throw error
		}
	}

	func connect() async throws {
		if self.status == .unavailable {
			Self.logger.log("\(#function) -  \(self.id) needs to check whether the service is available first")
			try await self.search()
		}
		guard self.status == .available else {
			Self.logger.warning("\(#function) - \(self.id) not able to connect: the service is not available")
			return
		}
		do {
			self.status = .connecting
			try await withTimeout(Specs.timeoutLimit) { @ServiceActor @Sendable in
				Self.logger.log("\(#function) - \(self.id) starting connection process simulation")
				try await self.simulateWork()
				if self.simulateConnectionFailure {
					Self.logger.log("\(#function) - \(self.id) simulating connection failure")
					throw SimulationError(message: .debug.simulationServiceConnectionFailure)
				}
				Self.logger.log("\(#function) - \(self.id) ending connection process simulation")
			}
			self.status = .connected
		} catch {
			self.status = .failure(error)
			throw error
		}
	}

	func disconnect() async throws {
		guard self.status == .connected else {
			Self.logger.log("\(#function) - \(self.id) was not connected, so no need to disconnect")
			return
		}
		do {
			self.status = .disconnecting
			try await withTimeout(Specs.timeoutLimit) { @ServiceActor @Sendable in
				Self.logger.log("\(#function) - \(self.id) starting disconnection process simulation")
				try await self.simulateWork()
				if self.simulateDisconnectionFailure {
					Self.logger.log("\(#function) - \(self.id) simulating disconnection failure")
					throw SimulationError(message: .debug.simulationServiceDisconnectionFailure)
				}
				Self.logger.log("\(#function) - \(self.id) ending disconnection process simulation")
			}
			self.status = .disconnected
		} catch {
			self.status = .failure(error)
			throw error
		}
	}

	func setDelegate(_ delegate: Services.ServiceDelegate) {
		self.delegate = delegate
	}
}

extension Services.SmokeService {
	private enum Specs {
		static let maxConnectionTime: Int = 5 // secs
		static let timeoutLimit: Duration = .seconds(4) // smaller than max to simulate timeout
	}

	struct SimulationError: LocalizedError {
		let message: LocalizedStringResource

		var errorDescription: String? {
			String(localized: self.message)
		}
	}
}

#endif
