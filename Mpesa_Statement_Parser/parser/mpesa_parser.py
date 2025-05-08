import PyPDF2
import pandas as pd
import re
from datetime import datetime
import os

def get_pdf_password(pdf_path):
    """Extract password from PDF filename."""
    filename = os.path.basename(pdf_path)
    # Extract numbers before the first underscore
    password = filename.split('_')[0]
    return password

def extract_text_from_pdf(pdf_path):
    """Extract text from PDF file."""
    password = get_pdf_password(pdf_path)
    with open(pdf_path, 'rb') as file:
        reader = PyPDF2.PdfReader(file)
        # Decrypt the PDF using the password
        if reader.is_encrypted:
            reader.decrypt(password)
        text = ""
        for page in reader.pages:
            text += page.extract_text()
    return text

def parse_mpesa_statement(text):
    """Parse MPESA statement text into structured data."""
    # Regular expression pattern to match transaction lines
    # This pattern assumes the following format:
    # Date Time Transaction Type Details Amount Balance
    pattern = r'(\d{2}/\d{2}/\d{2})\s+(\d{2}:\d{2})\s+([A-Za-z\s]+)\s+([A-Za-z0-9\s]+)\s+([\d,]+\.\d{2})\s+([\d,]+\.\d{2})'
    
    transactions = []
    for match in re.finditer(pattern, text):
        date, time, trans_type, details, amount, balance = match.groups()
        
        # Convert date string to datetime object
        date_obj = datetime.strptime(date, '%d/%m/%y')
        
        # Remove commas from amount and balance and convert to float
        amount = float(amount.replace(',', ''))
        balance = float(balance.replace(',', ''))
        
        transactions.append({
            'Date': date_obj,
            'Time': time,
            'Transaction Type': trans_type.strip(),
            'Details': details.strip(),
            'Amount': amount,
            'Balance': balance
        })
    
    return transactions

def main():
    # Path to the PDF file
    pdf_path = '/Users/thadeusmwalo/Documents/Jireh_Health/Mpesa_Statement_Parser/Mpesa_pdf_statement/28772865_MPESA_Statement_20220101_to_20220131_254726964348.pdf'
    
    # Extract text from PDF
    text = extract_text_from_pdf(pdf_path)
    
    # Parse transactions
    transactions = parse_mpesa_statement(text)
    
    # Create DataFrame
    df = pd.DataFrame(transactions)
    
    # Save to CSV
    output_csv = 'mpesa_transactions.csv'
    df.to_csv(output_csv, index=False)
    print(f"Data saved to {output_csv}")
    
    # Display DataFrame
    print("\nFirst few transactions:")
    print(df.head())
    
    return df

if __name__ == "__main__":
    df = main() 