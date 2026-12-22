HAMRO BAZAR 2 - KYC SAVE / DELETE UPDATE

यो ZIP तपाईंले पठाउनुभएको HAMRO_BAZAR_Admin_ID_8_Digit_Update.zip कै आधारमा तयार गरिएको हो।
अघिल्ला सुविधाहरू र Admin को वास्तविक Supabase UUID परिवर्तन गरिएको छैन।

नयाँ सुधार:
- KYC जाँच बाँकी, स्वीकृत र अस्वीकृत प्रत्येक ग्राहकको विवरण/स्थिति सुरक्षित गर्ने पुरानो Save सुविधा यथावत्।
- प्रत्येक KYC कार्डमा 'KYC रेकर्ड Delete गर्नुहोस्' बटन थपिएको छ।
- Delete अघि पुष्टि सोधिन्छ।
- Delete गर्दा ग्राहकको KYC स्थिति 'deleted' हुन्छ र KYC सम्बन्धित ठेगाना, नागरिकता नम्बर तथा प्रोफाइल/नागरिकता फोटोका Storage फाइलहरू हटाइन्छ।
- Delete भएका KYC रेकर्ड तीनवटा Pending/Verified/Rejected सूचीमा देखिँदैनन्।
- ग्राहकको Supabase Auth/Login खाता, अर्डर, बिक्री तथा अन्य रेकर्ड हटाइँदैन।

महत्त्वपूर्ण SQL कदम:
1. Supabase Dashboard खोल्नुहोस्।
2. SQL Editor मा जानुहोस्।
3. यस ZIP भित्रको admin_kyc_delete_upgrade.sql फाइलको सम्पूर्ण SQL Run गर्नुहोस्।
4. त्यसपछि ZIP भित्रको hb_work फोल्डरका सामग्री Netlify site root मा deploy गर्नुहोस् (index.html root मा हुनुपर्छ)।

सुरक्षा:
- SQL मा हालको प्रोजेक्टको Admin UID (ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be) नै प्रयोग गरिएको छ, जुन यस प्रोजेक्टको KYC migration मा रहेको UID सँग मिल्छ।
- ग्राहकको खाता वा अर्डर हटाउने कुनै delete action थपिएको छैन।
- फोटो हटाउन storage policy आवश्यक भएकाले SQL migration बिना Delete पूरा हुँदैन।
- यो अपडेट वास्तविक Netlify/Supabase मा deploy गरी live परीक्षण गरिएको छैन। पहिले backup राखेर परीक्षण गर्नुहोस्।
