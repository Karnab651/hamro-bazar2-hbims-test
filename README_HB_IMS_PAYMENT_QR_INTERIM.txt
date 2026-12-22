HB-IMS – Interim QR Payment Update

- Reuses the existing Hamro Bazar checkout eSewa QR and Bank QR images/details.
- Adds these QR instructions to the HB-IMS Admin > Payment tab.
- Adds clearer payment channel labels for Bank QR/Mobile Banking and Wallet.
- This is a manual-transfer / manual-verification workflow only.
- The Admin must verify the money has arrived before recording/confirming the installment.
- No automatic eSewa/Khalti/Fonepay/ConnectIPS API or bank settlement is implemented.
- After firm registration, replace the QR image and account details in the existing paymentQR object in index.html.
- Existing order checkout payment code and QR configuration are left unchanged.
- No SQL migration is included or required for this UI-only change.
