# Task: Generate PDF Report in Statistics Screen

## Steps to Complete:
- [x] 1. Update _exportData method to fetch all transactions and loans
- [x] 2. Implement PDF document generation with transaction summary
- [x] 3. Add category breakdown section to PDF
- [x] 4. Add loan summary (Loans Given and Borrowed) to PDF
- [x] 5. Add download/share functionality using printing package
- [x] 6. Test the PDF generation and download

## Plan Details:
- The PDF will include:
  - Title: "Financial Statistics Report"
  - Period selected and date generated
  - Summary section (Total Income, Total Expenses, Net Balance, Savings Rate)
  - Income breakdown by category
  - Expenses breakdown by category
  - Loans summary (Total Given, Total Borrowed, Remaining amounts)
- Use pw.Document from pdf package to build the PDF
- Use Printing.sharePdf() for easy sharing/downloading

