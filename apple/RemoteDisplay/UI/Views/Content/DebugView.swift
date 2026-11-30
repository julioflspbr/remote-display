//
//  DebugView.swift
//  RemoteDisplay
//
//  Created by Júlio Flores on 01/12/2026.
//

import SwiftUI

struct DebugView: View {
	var body: some View {
		#if DEBUG
		SmokeServiceView()
		#else
		EmptyView()
		#endif
	}
}
