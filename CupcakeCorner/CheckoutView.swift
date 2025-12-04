//
//  CheckoutView.swift
//  CupcakeCorner
//
//  Created by Ali Soner Inceoglu on 04.12.25.
//

import SwiftUI

struct CheckoutView: View {
    var order: Order
    
    @State private var confirmationMessage = ""
    @State private var showingConfirmation = false
    
    var body: some View {
        ScrollView {
            VStack {
                AsyncImage(url: URL(string: "https://hws.dev/img/cupcakes@3x.jpg"), scale: 3) { image in
                    image
                        .resizable()
                        .scaledToFit()
                } placeholder: {
                    ProgressView()
                }
                .frame(height: 233)
            }
            
            Text("Your total cost is : \(order.cost, format: .currency(code: "USD"))")
                .font(.title)
            
            Button("Place Order") {
                Task {
                    await placeOrder()
                }
            }
            .padding()
        }
        .navigationTitle("Check out")
        .navigationBarTitleDisplayMode(.inline)
        .scrollBounceBehavior(.basedOnSize)
        .alert("Thank you!", isPresented: $showingConfirmation) {
            Button("OK") { }
        } message: {
            Text(confirmationMessage)
        }
    }
    
    func placeOrder() async {
        guard let encoded = try? JSONEncoder().encode(order) else {
            print("Failed to encode order")
            return
        }
        print(String(decoding: encoded, as: UTF8.self))
        
        let url = URL(string: "https://reqres.in/api/custom/cupcakes")!
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        //request.setValue("api-key-with-write/manage-permissions", forHTTPHeaderField: "x-api-key")
        request.httpMethod = "POST"
        
        do {
            let (data, response) = try await URLSession.shared.upload(for: request, from: encoded)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("Invalid response type: \(type(of: response))")
                throw URLError(.badServerResponse)
            }
            print("HTTP status: \(httpResponse.statusCode)")
            guard (200...299).contains(httpResponse.statusCode) else {
                let body = String(data: data, encoding: .utf8) ?? "<no body>"
                print("Server returned status \(httpResponse.statusCode). Body: \(body)")
                confirmationMessage = "Checkout failed (\(httpResponse.statusCode)). Please try again."
                showingConfirmation = true
                return
            }
            
            let decodedOrder = try JSONDecoder().decode(Order.self, from: data)
            
            confirmationMessage = "Your order \(decodedOrder.quantity) x \(Order.types[decodedOrder.type].lowercased()) cupcakes is on its way!"
            showingConfirmation = true
        } catch {
            print("Check out failed: \(error.localizedDescription)")
            confirmationMessage = "Checkout failed: \(error.localizedDescription)"
            showingConfirmation = true
        }
    }
}

#Preview {
    CheckoutView(order: Order())
}
