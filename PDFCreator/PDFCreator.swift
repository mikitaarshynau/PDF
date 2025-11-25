//
//  PDFCreator.swift
//  PDFCreator
//
//  Created by Никита Аршинов on 24.11.25.
//

import Foundation
import PDFKit
import UIKit

class PDFCreator {

    func createEstimatePDF(
        fileName: String,
        logoPath: String
    ) -> URL {

        let pdfMetaData = [
            kCGPDFContextCreator: "My App",
            kCGPDFContextAuthor: "Me",
            kCGPDFContextTitle: "Estimate"
        ]

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]

        let pageWidth: CGFloat = 595.2   // A4 width
        let pageHeight: CGFloat = 841.8  // A4 height
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)

        // Куда сохраняем PDF
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(fileName).pdf")

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)

        try? renderer.writePDF(to: url) { context in
            context.beginPage()

            // Draw header block
            drawHeader(context: context.cgContext, pageRect: pageRect, logoPath: logoPath)

            // Draw details
            drawDetails(context: context.cgContext, offsetY: 180)

            // Draw items table
            drawItemsTable(context: context.cgContext, offsetY: 300)

            // Totals
            drawTotals(context: context.cgContext, offsetY: 520)

            // Terms
            drawTerms(context: context.cgContext, offsetY: 600)
        }

        return url
    }

    // MARK: - Drawing blocks manually

    private func drawHeader(context: CGContext, pageRect: CGRect, logoPath: String) {
        let headerRect = CGRect(x: 0, y: 0, width: pageRect.width, height: 150)

        // Фон — синий
        context.setFillColor(UIColor(red: 0/255, green: 43/255, blue: 92/255, alpha: 1).cgColor)
        context.fill(headerRect)

        // Заголовок
        let title = "Estimate" as NSString
        let attributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.white,
            .font: UIFont.boldSystemFont(ofSize: 34)
        ]
        title.draw(at: CGPoint(x: 24, y: 24), withAttributes: attributes)

        // Логотип
        if let img = UIImage(contentsOfFile: logoPath) {
            let rect = CGRect(x: 24, y: 70, width: 80, height: 80)
            img.draw(in: rect)
        }

        // Company info
        let rightText = """
        Business Name
        Street Address Line 01
        Street Address Line 02
        +1 (999)-999-9999
        Email Address
        Website
        """ as NSString

        let rightAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: 13)
        ]

        rightText.draw(
            in: CGRect(x: pageRect.width - 220, y: 24, width: 200, height: 150),
            withAttributes: rightAttributes
        )
    }

    private func drawDetails(context: CGContext, offsetY: CGFloat) {
        let labelAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 14),
            .foregroundColor: UIColor.black
        ]

        let infoAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 12),
            .foregroundColor: UIColor.darkGray
        ]

        ("ESTIMATE DETAILS" as NSString)
            .draw(at: CGPoint(x: 24, y: offsetY), withAttributes: labelAttributes)

        ("Estimate #: 0000" as NSString)
            .draw(at: CGPoint(x: 24, y: offsetY + 24), withAttributes: infoAttributes)

        ("Estimate Date: 01/01/2025" as NSString)
            .draw(at: CGPoint(x: 24, y: offsetY + 42), withAttributes: infoAttributes)



        ("PREPARED FOR:" as NSString)
            .draw(at: CGPoint(x: 300, y: offsetY), withAttributes: labelAttributes)

        ("Customer Name\nStreet Line 1\nStreet Line 2" as NSString)
            .draw(
                in: CGRect(x: 300, y: offsetY + 24, width: 250, height: 70),
                withAttributes: infoAttributes
            )
    }

    private func drawItemsTable(context: CGContext, offsetY: CGFloat) {

        let headers = ["Item/Service", "Description", "QTY", "Rate", "Amount"]
        let colWidths: [CGFloat] = [160, 180, 60, 80, 80]
        let startX: CGFloat = 24
        var x = startX

        let headerAttr: [NSAttributedString.Key : Any] = [
            .font: UIFont.boldSystemFont(ofSize: 12)
        ]

        // Draw header row
        for (i, title) in headers.enumerated() {
            (title as NSString).draw(
                in: CGRect(x: x, y: offsetY, width: colWidths[i], height: 20),
                withAttributes: headerAttr
            )
            x += colWidths[i]
        }

        context.setStrokeColor(UIColor.lightGray.cgColor)
        context.setLineWidth(1)
        context.move(to: CGPoint(x: startX, y: offsetY + 24))
        context.addLine(to: CGPoint(x: 550, y: offsetY + 24))
        context.strokePath()

        // Example rows
        let rows = [
            ("Placeholder", "Text here", "1", "100", "100"),
            ("Placeholder", "Text here", "2", "50", "100")
        ]

        var y = offsetY + 30

        for row in rows {
            x = startX
            let cols = [row.0, row.1, row.2, row.3, row.4]

            for (i, text) in cols.enumerated() {
                (text as NSString).draw(
                    in: CGRect(x: x, y: y, width: colWidths[i], height: 20),
                    withAttributes: [.font: UIFont.systemFont(ofSize: 12)]
                )
                x += colWidths[i]
            }
            y += 24
        }
    }

    private func drawTotals(context: CGContext, offsetY: CGFloat) {
        let attributes: [NSAttributedString.Key : Any] = [
            .font: UIFont.boldSystemFont(ofSize: 14)
        ]

        let text = """
        Subtotal: 200
        Tax: 0
        TOTAL: 200
        """ as NSString

        text.draw(
            in: CGRect(x: 350, y: offsetY, width: 200, height: 80),
            withAttributes: attributes
        )
    }

    private func drawTerms(context: CGContext, offsetY: CGFloat) {

        ("TERMS" as NSString).draw(
            at: CGPoint(x: 24, y: offsetY),
            withAttributes: [.font: UIFont.boldSystemFont(ofSize: 14)]
        )

        ("Payment due in 30 days" as NSString).draw(
            at: CGPoint(x: 24, y: offsetY + 22),
            withAttributes: [.font: UIFont.systemFont(ofSize: 12)]
        )

        ("CONDITIONS / INSTRUCTIONS" as NSString).draw(
            at: CGPoint(x: 24, y: offsetY + 60),
            withAttributes: [.font: UIFont.boldSystemFont(ofSize: 14)]
        )
    }
}
