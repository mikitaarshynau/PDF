//
//  ContentView.swift
//  PDFCreator
//
//  Created by Никита Аршинов on 24.11.25.
//

import SwiftUI
import TPPDF

struct ContentView: View {
    @State private var pdfURL: URL?

    var body: some View {
        VStack {
            if let pdfURL = pdfURL {
                PDFKitView(url: pdfURL)
            } else {
                Text("Empty")
            }
        }
        .onAppear {
            createPDF()
        }
    }
    
    func createPDF() {
//        let headerData = HeaderData(
//            title: "Estimate",
//            businessName: "Bob Foundation",
//            addresses: ["J Sierakowskiego 4", "14 Boveney Road"],
//            phoneNumber: "+1(999)2323231",
//            email: "bob@gmail.com",
//            website: "www.bob-foundation.com"
//        )
//        let estimate = EstimateData(headerData: headerData)
//
//        pdfURL = try? EstimatePDFBuilder().buildPDF(data: estimate)
        
        let creator = PDFCreator()
        pdfURL = creator.createEstimatePDF(
            fileName: "Estimate",
            logoPath: "/mnt/data/Frame 7.png"   // ← твой логотип
        )
    }
}

#Preview {
    ContentView()
}
