//
//  ServicesView.swift
//  RemoteDisplay
//
//  Created by Júlio Flores on 26/09/2026.
//

import SwiftUI

struct ServicesView: View {
	@State private var viewModel = ServicesViewModel()
	@Environment(\.serviceController) private var serviceController
	@Environment(\.alertController) private var alertController

	var body: some View {
		VStack {
			ForEach(viewModel.services) { service in
				ServiceButton(
					image: service.icon,
					color: service.status.color,
					isTransient: service.status.isTransient,
					action: {
						self.executeSafe {
							try await viewModel.callToAction(for: service)
						}
					}
				)
				.frame(width: 30, height: 30)
			}
		}
		.onChange(of: serviceController, initial: true) {
			self.executeSafe {
				try await self.viewModel.setServiceController(self.serviceController)
			}
		}
	}

	private func executeSafe(_ command: @escaping () async throws -> Void) {
		Task {
			do {
				try await command()
			} catch {
				await self.alertController?.stack(error: error)
			}
		}
	}
}

#Preview {
	ServicesView()
		.previewBackground()
		.environment(\.serviceController, ServiceController.preview([
			(.Service.bluetooth, .unavailable),
			(.Service.cloud, .available),
			(.Service.wifi, .connecting),
			(.Service.smoke, .searching)
		]))
}
