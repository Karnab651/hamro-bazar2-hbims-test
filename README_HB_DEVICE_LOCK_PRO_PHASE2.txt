HB-Device Lock Pro — Phase 2

यो अपडेट Hamro Bazar 2 को हालको Admin Panel भित्रै चल्ने additive update हो। HB-IMS का पुराना ग्राहक/उपकरण/सम्झौता/भुक्तानी डाटा मेटाउने migration छैन।

नयाँ सुविधा:
- Device विवरणमा Model र Serial Number सम्पादन
- Admin बाट Lock/Unlock अनुरोध राख्ने
- अनुरोध इतिहास हेर्ने
- पुरानो Device Delete RPC बटन यथावत्

महत्त्वपूर्ण: Lock/Unlock अनुरोध मात्र database मा सुरक्षित हुन्छ। वास्तविक Android/Windows device lock वा unlock हुँदैन। त्यसका लागि आधिकारिक MDM tenant, device enrollment, server-side connector/Edge Function, credentials र vendor API setup आवश्यक छ। API secret HTML/Browser मा नराख्नुहोस्।

स्थापना:
1. Supabase SQL Editor मा HB_DEVICE_LOCK_PRO_PHASE2.sql पूरै चलाउनुहोस्।
2. SQL सफल भएपछि यो ZIP staging/test Netlify site मा deploy गर्नुहोस्।
3. Admin login गरी HB-Device Lock Pro खोल्नुहोस्।
4. Demo/test device मा Edit र Lock request परीक्षण गर्नुहोस्। History मा awaiting_connector देखिनु अपेक्षित हो।
5. Production मा deploy नगर्नुहोस् जबसम्म test, schema compatibility, RLS, backup जाँच पूरा हुँदैन।

SQL table hb_device_lock_requests ले device हटेपछि पनि request history राख्न device_id लाई NULL बनाउँछ र snapshot राख्छ।
