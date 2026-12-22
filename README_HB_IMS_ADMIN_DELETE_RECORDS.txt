HAMRO BAZAR 2 – HB-IMS ADMIN DELETE RECORDS UPDATE

नयाँ सुविधा:
1. Admin ले सम्झौता सूचीबाट छानेको सम्झौता मेटाउन सक्छ।
2. Admin ले भुक्तानी सूचीबाट छानेको भुक्तानी मेटाउन सक्छ।
3. प्रत्येक Delete अघि confirmation, कारण र Admin password पुनः प्रमाणीकरण आवश्यक हुन्छ।
4. स्वीकृत भुक्तानी मेटाउँदा सोही किस्ताको amount_paid घटाइन्छ र schedule status पुनः मिलाइन्छ।
5. सम्झौतामा confirmed payment बाँकी छ भने सम्झौता Delete रोक्छ। पहिले सम्बन्धित confirmed payment अलग्गै Delete गरी रकम मिलाउनुपर्छ।
6. सम्झौता Delete गर्दा त्यसै सम्झौताका schedules र pending/failed payments मात्र मेटिन्छन्। Customer/device records रहन्छन्।
7. Delete को snapshot HB-IMS audit log मा सुरक्षित हुन्छ।

INSTALL:
- पहिले Supabase database backup/export र live site backup लिनुहोस्।
- HB_IMS_ADMIN_DELETE_RECORDS_UPGRADE.sql Supabase SQL Editor मा चलाउनुहोस्।
- index.html लाई project root मा राखेर test environment मा मात्र पहिले परीक्षण गर्नुहोस्।
- SQL migration सफल भएपछि मात्र UI प्रयोग गर्नुहोस्।
- यो migration चलाउनु अघि पुरानो HB-IMS migration को अवस्था जाँच्नुहोस्; यो नयाँ छुट्टै migration हो।
- Live deploy अघि test customer/device/contract र payment प्रयोग गरी परीक्षण गर्नुहोस्।

सीमा:
- सम्झौता मेटाउँदा customer र device मेटिँदैनन्।
- audit log मेटिँदैन।
- payment record delete गर्दा हिसाब reversal केवल सम्बन्धित schedule मा हुन्छ।
- वास्तविक Android/Windows MDM lock integration यस update मा समावेश छैन।


UPDATE: DELETE WITHOUT ADMIN PASSWORD RE-LOGIN
- Delete payment/contract now asks for reason and uses the existing signed-in Admin session.
- Run the updated HB_IMS_ADMIN_DELETE_RECORDS_UPGRADE.sql in Supabase SQL Editor once.
- Then deploy this ZIP to the TEST site first.
- Server-side auth.uid() Admin UID check and required deletion reason remain enabled.

Customer and device deletion update:
- Admin can permanently delete a customer only after exact-name confirmation and reason; customer deletion is blocked while any device or contract remains.
- Admin can permanently delete a device with a reason; device deletion is blocked while a contract references it. Device identifiers are removed with that device.
- Neither action asks for the Admin password again; the logged-in fixed Admin UID is still checked server-side.
- Run HB_IMS_DELETE_NO_RELOGIN_SECURITY_UPDATE.sql in Supabase SQL Editor before deploying this ZIP.


DEVICE DELETE FIX (TEST SITE)
- उपकरण Delete गर्दा त्यससँग जोडिएका सम्झौता, किस्ता तालिका र भुक्तानी रेकर्ड पनि हट्छन्।
- ग्राहकको मूल खाता हट्दैन।
- उपकरण, सम्झौता, किस्ता र भुक्तानीको snapshot Audit Log मा राखिन्छ।
- Lock request history लाई ON DELETE SET NULL मार्फत राख्ने प्रयास हुन्छ।
- यो अपडेट पहिले नयाँ Netlify परीक्षण साइटमै मात्र जाँच्नुहोस्; Original वेबसाइटमा Deploy नगर्नुहोस्।


अतिरिक्त Delete सुविधा (२० डिसेम्बर २०२६):
- Active र Archived ग्राहक दुवैमा छुट्टै स्थायी Delete बटन। ग्राहकसँग उपकरण/सम्झौता बाँकी भए सुरक्षा कारणले Delete रोकिन्छ; पहिले सम्बन्धित रेकर्डहरू अलग-अलग मिलाउनुपर्छ।
- Lock/Unlock अनुरोध इतिहासमा प्रत्येक रेकर्डको छुट्टै Delete बटन। छानेको इतिहास मात्र हट्छ र त्यसको snapshot hb_installment_audit_logs मा सुरक्षित हुन्छ।
- SQL Editor मा HB_IMS_DELETE_NO_RELOGIN_SECURITY_UPDATE.sql को अपडेट गरिएको पूर्ण SQL चलाउनुहोस्।
- यो अपडेट परीक्षण साइटमा मात्र जाँच्नुहोस्। वास्तविक वेबसाइटमा डिप्लोय नगर्नुहोस् जबसम्म सबै Delete परीक्षण सफल हुँदैनन्।
