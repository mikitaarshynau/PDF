//
//  EstimatePDFBuilder.swift
//  PDFCreator
//
//  Created by Никита Аршинов on 24.11.25.
//

import Foundation
import TPPDF
import UIKit

struct HeaderData {
    let title: String
    let businessName: String
    let addresses: [String]
    let phoneNumber: String
    let email: String
    let website: String
}

struct EstimateData {
    let headerData: HeaderData
}

class EstimatePDFBuilder {

    /// Вернёт URL сгенерированного PDF (throws при ошибке)
    func buildPDF(data: EstimateData) throws -> URL {
        let document = PDFDocument(format: .a4)

        document.add(section: headerSection(data.headerData))

        // ============== GENERATE FILE ==============
        let generator = PDFGenerator(document: document)
        generator.debug = true
        // Сгенерируем файл в Documents (filename без расширения)
        return try generator.generateURL(filename: "Estimate")
    }
    
    
    private func headerSection(_ data: HeaderData) -> PDFSection {
        let section = PDFSection(columnWidths: [0.5, 0.5])
        
        section.columns[0].set(font: .systemFont(ofSize: 42, weight: .bold))
        section.columns[0].add(.left, text: data.title)
        
        section.columns[1].add(table: businessInfoTable(data))
        return section
    }
    
    private func businessInfoTable(_ data: HeaderData) -> PDFTable {
        let table = PDFTable(rows: 6, columns: 1)
        
        table[0,0].alignment = .right
        
        table[0,0].content = data.businessName.asTableContent
        table[1,0].content = data.phoneNumber.asTableContent
        table[2,0].content = data.email.asTableContent
        table[3,0].content = data.website.asTableContent
    
        return table
    }
    
    private func addressesGroup(_ addresses: [String]) -> PDFGroup {
        let group = PDFGroup(allowsBreaks: false)
        
        group.set(font: .systemFont(ofSize: 18))
        group.set(textColor: .black)
        
        addresses.forEach { address in
            group.add(space: 6)
            group.add(text: address)
        }

        return group
    }
}
