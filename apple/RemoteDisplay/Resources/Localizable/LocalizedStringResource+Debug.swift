//
//  LocalizedStringResource+Debug.swift
//  RemoteDisplay
//
//  Created by Júlio Flores on 21/09/2026.
//

#if DEBUG

import Foundation

extension LocalizedStringResource {
	enum debug {
		static let simulationServiceConnectionFailure = LocalizedStringResource("SIMULATION_SERVICE_CONNECTION_FAILURE", table: .debug)
		static let simulationServiceDisconnectionFailure = LocalizedStringResource("SIMULATION_SERVICE_DISCONNECTION_FAILURE", table: .debug)
		static let simulationServiceSearchFailure = LocalizedStringResource("SIMULATION_SERVICE_SEARCH_FAILURE", table: .debug)
		
		static let smokeServiceToggleFailureOnConnection = LocalizedStringResource("SMOKE_SERVICE_TOGGLE_FAILURE_ON_CONNECTION", table: .debug)
		static let smokeServiceToggleFailureOnDisconnection = LocalizedStringResource("SMOKE_SERVICE_TOGGLE_FAILURE_ON_DISCONNECTION", table: .debug)
		static let smokeServiceToggleFailureOnSearch = LocalizedStringResource("SMOKE_SERVICE_TOGGLE_FAILURE_ON_SEARCH", table: .debug)
	}
}

private extension String {
	static let debug = "Localizable.debug"
}

#endif
