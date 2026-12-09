//
//  Service.swift
//  RemoteDisplay
//
//  Created by Júlio Flores on 11/09/2026.
//

enum Services {
	@ServiceActor
	protocol Service: Identifiable, Sendable {
		var id: String { get }
		var status: Status { get }
		func search() async throws
		func connect() async throws
		func disconnect() async throws
		func setDelegate(_ delegate: any Services.ServiceDelegate)
	}

	@ServiceActor
	protocol ServiceDelegate: AnyObject {
		func serviceDidUpdateStatus(_ service: any Service)
	}
}

extension Services.Service {
	func setDelegate(_ delegate: any Services.ServiceDelegate) {
	}
}
