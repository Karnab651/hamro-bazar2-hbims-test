HAMRO BAZAR - HB-IMS PHASE 1 ADMIN MODULE

यो अपडेटमा मुख्य index.html भित्र Admin Login पछि देखिने HB-IMS मोड्युल थपिएको छ।
सुविधाहरू:
- किस्ता ग्राहक दर्ता र सूची
- Windows 10/11 Laptop तथा Android/iPhone उपकरण दर्ता
- उपकरणको Serial Number र वैकल्पिक IMEI पहिचान रेकर्ड
- नगद मूल्य, अग्रिम रकम, किस्ता संख्या र पहिलो मिति सहित सम्झौता
- मासिक किस्ता तालिका स्वतः सिर्जना (७ दिन grace नीति DB मा सुरक्षित)
- Admin द्वारा Cash/Bank/Wallet/Gateway/Other भुक्तानी पुष्टि रेकर्ड
- Admin dashboard का आधारभूत गणना र सूची

आवश्यकता:
- Supabase मा HB-IMS Phase 1 SQL सफलतापूर्वक चलाइएको हुनुपर्छ।
- Admin Supabase Auth UID: ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be

सुरक्षा/सीमा:
- यो Admin-only पहिलो UI चरण हो; ग्राहकको छुट्टै पोर्टल र Auth customer linking अर्को चरणमा हुनेछ।
- Online gateway को वास्तविक server-side transaction verification अझै जोडिएको छैन। UI बाट Gateway छान्नु मात्र प्रमाणित भुक्तानी होइन; Admin-confirmed record मात्र हाल सुरक्षित हुन्छ।
- Windows formatting वा Factory Reset पछि स्वतः लक गर्ने OEM/MDM agent वा vendor integration यो चरणमा छैन।
- management_verified=false र lock_eligible=false नै राखिन्छ; कुनै lock command पठाइँदैन।
- SQL/RLS समस्या आएमा error देखिन्छ; existing Hamro Bazar tables/data लाई यो UI ले परिवर्तन गर्दैन।

INSTALL:
1. मूल ZIP को backup राख्नुहोस्।
2. यस ZIP भित्रको hb_work/index.html लाई हालको hosting project को index.html सँग replace गर्नुहोस् (अन्य फाइल नहटाउनुहोस्)।
3. अहिले Deploy गर्न आवश्यक छैन; स्थानीय रूपमा परीक्षण गर्न सकिन्छ।
