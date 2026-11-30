import Foundation

// Test the canonical function behavior
print("Testing canonical function:")
print("canonical(\" Intensity \") = \"\(FixtureSwap.canonical(" Intensity "))\"")
print("canonical(\"R\") = \"\(FixtureSwap.canonical("R"))\"")
print("canonical(\"Zoom\") = \"\(FixtureSwap.canonical("Zoom"))\"")

// Test the map function with first test case
let values1: [String: Double] = ["Intensity": 0.8, "R": 1, "Green": 0.5, "Zoom": 0.3, "Dim": 0.2]
let result1 = FixtureSwap.map(values: values1, to: ["Dimmer", "Red", "Green", "Blue"])
print("\nFirst test case:")
print("mapped: \(result1.mapped)")
print("dropped: \(result1.dropped)")

// Test the map function with second test case
let result2 = FixtureSwap.map(values: ["W": 0.4], to: ["White", "white"])
print("\nSecond test case:")
print("mapped: \(result2.mapped)")
print("dropped: \(result2.dropped)")