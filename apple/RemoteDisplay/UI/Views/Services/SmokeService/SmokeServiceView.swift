//
//  SmokeServiceView.swift
//  RemoteDisplay
//
//  Created by Júlio Flores on 27/11/2026.
//

#if DEBUG
import SwiftUI

struct SmokeServiceView: View {
	@Environment(\.serviceController) private var serviceController
	@State private var viewModel = SmokeViewModel()
	@State var isPresented = false

	var body: some View {
		Group {
			if viewModel.containsSmokeService {
				ZStack(alignment: .bottom) {
					SmokeServiceFailureControl(isPresented: $isPresented,viewModel: $viewModel)
					SmokeServiceControlButton(isPresented: $isPresented)
				}
			}
		}
		.onChange(of: serviceController, initial: true) {
			self.viewModel.setServiceController(self.serviceController)
		}
	}
}

private struct SmokeServiceControlButton: View {
	@Binding var isPresented: Bool

	var body: some View {
		HStack {
			Button {
				withAnimation {
					self.isPresented.toggle()
				}
			} label: {
				Image.Service.smoke
					.renderingMode(.template)
					.resizable()
					.aspectRatio(contentMode: .fit)
					.frame(height: 18)
					.foregroundStyle(Color.Service.failed.opacity(0.5))
			}
			Spacer()
		}
		.padding(.horizontal)
		.ignoresSafeArea()
	}
}

private struct SmokeServiceFailureControl: View {
	@Binding var isPresented: Bool
	@Binding var viewModel: SmokeViewModel

	var body: some View {
		Group {
			if isPresented {
				VStack {
					Toggle(.debug.smokeServiceToggleFailureOnSearch, isOn: $viewModel.simulateSearchFailure)
					Toggle(.debug.smokeServiceToggleFailureOnConnection, isOn: $viewModel.simulateConnectionFailure)
					Toggle(.debug.smokeServiceToggleFailureOnDisconnection, isOn: $viewModel.simulateDisconnectionFailure)
				}
				.padding([.horizontal, .top])
				.background {
					RoundedRectangle(cornerRadius: 20)
						.fill(.white)
						.ignoresSafeArea()
				}
				.onTapGesture {
					withAnimation {
						self.isPresented = false
					}
				}
				.transition(
					.move(edge: .bottom)
					.combined(with: .opacity)
				)
			}
		}
	}
}
#endif

#Preview {
	ZStack(alignment: .bottom) {
		VStack {
			Text("Preview the SmokeService control sheet")
				.padding(50)
			Spacer()
		}

		SmokeServiceView()
	}
	.frame(maxWidth: .infinity, maxHeight: .infinity)
	.background(.secondary)
}
