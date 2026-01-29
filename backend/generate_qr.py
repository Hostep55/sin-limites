#!/usr/bin/env python3
"""
QR Code Generator for Sin Límites
Generates QR codes for each table using the seed data
"""

import json
import qrcode
import os
from pathlib import Path

def generate_qr_codes():
    # Load QR data
    with open('qr_data.json', 'r') as f:
        qr_data = json.load(f)
    
    # Create output directory
    output_dir = Path('qr_codes')
    output_dir.mkdir(exist_ok=True)
    
    print('🎨 Generating QR codes for tables...\n')
    
    for table_data in qr_data:
        table_number = table_data['tableNumber']
        qr_content = table_data['qrContent']
        
        # Create QR code
        qr = qrcode.QRCode(
            version=1,
            error_correction=qrcode.constants.ERROR_CORRECT_H,
            box_size=10,
            border=4,
        )
        qr.add_data(qr_content)
        qr.make(fit=True)
        
        # Generate image
        img = qr.make_image(fill_color="black", back_color="white")
        
        # Save image
        filename = output_dir / f'table_{table_number:02d}.png'
        img.save(filename)
        
        print(f'✅ Generated QR code for Table {table_number}: {filename}')
        print(f'   Content: {qr_content}')
        print(f'   Deep Link: {table_data["deepLink"]}\n')
    
    print(f'\n🎉 All QR codes generated in {output_dir}/')
    print('\nTo use:')
    print('1. Print these QR codes')
    print('2. Place one on each physical table')
    print('3. Guests scan with the Sin Límites app')

if __name__ == '__main__':
    generate_qr_codes()
