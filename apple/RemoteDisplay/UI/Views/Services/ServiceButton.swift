//
//  ServiceButton.swift
//  RemoteDisplay
//
//  Created by Júlio Flores on 24/09/2026.
//

import SwiftUI

struct ServiceButton: View {
	let image: Image
	let status: Services.Status
	let action: () -> Void

	@State private var colorAnimator: ServiceColorAnimator

	init(image: Image, status: Services.Status, action: @escaping () -> Void) {
		self.image = image
		self.status = status
		self.action = action
		_colorAnimator = State(initialValue: ServiceColorAnimator(status: status))
	}

	var body: some View {
		ServiceButtonContent(image: image, color: colorAnimator.currentColor)
			.onTapGesture(perform: action)
			.onChange(of: status, initial: true) {
				self.colorAnimator.status = self.status
			}
	}
}

struct ServiceButtonContent: View {
	let image: Image
	let color: Color

	var body: some View {
		VStack {
			image
				.resizable()
				.scaledToFit()
				.padding(5)
				.foregroundStyle(color)
		}
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.aspectRatio(1, contentMode: .fit)
		.background {
			RoundedRectangle(cornerRadius: 2)
				.stroke(color, lineWidth: 1)
		}
	}
}

@Observable @MainActor
private final class ServiceColorAnimator {
	private(set) var currentColor: Color

	@ObservationIgnored var status: Services.Status {
		didSet {
			self.animate()
		}
	}

	@ObservationIgnored private var animationTask: Task<Void, Never>?

	init(status: Services.Status) {
		self.status = status
		self.currentColor = self.status.transientColor ?? self.status.finalColor
		self.animate()
	}

	private func animate() {
		self.animationTask?.cancel()

		if let transientColor = status.transientColor {
			self.animationTask = Task {
				await withCheckedContinuation { @MainActor continuation in
					withAnimation(.linear) {
						if self.currentColor == transientColor {
							self.currentColor = self.status.finalColor
						} else {
							self.currentColor = transientColor
						}
					} completion: {
						continuation.resume()
					}
				}
				if !Task.isCancelled {
					self.animate()
				}
			}
		} else {
			self.animationTask = nil
			withAnimation(.linear.speed(2.0)) {
				self.currentColor = self.status.finalColor
			}
		}
	}
}

#Preview {
	let size: CGFloat = 30
	struct PreviewError: Error {
	}

	return Grid {
		GridRow {
			Group {
				ServiceButton(image: .Service.smoke, status: .unavailable, action: {})
				ServiceButton(image: .Service.smoke, status: .available, action: {})
			}
			.frame(width: size, height: size)
		}

		GridRow {
			Group {
				ServiceButton(image: .Service.wifi, status: .failure(PreviewError()), action: {})
				ServiceButton(image: .Service.wifi, status: .connected, action: {})
			}
			.frame(width: size, height: size)
		}

		GridRow {
			Group {
				ServiceButton(image: .Service.bluetooth, status: .connected, action: {})
				ServiceButton(image: .Service.cloud, status: .failure(PreviewError()), action: {})
			}
			.frame(width: size, height: size)
		}
	}
	.previewBackground()
}
