//
//  AppState.swift
//  caroccaTaxi
//
//  Created by Ernesto Carocca on 2026-02-12.
//
import Foundation
import Combine


@MainActor
class AppState: ObservableObject {
    @Published var isLoggedIn: Bool = false
}

