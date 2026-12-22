HAMRO BAZAR – HB-IMS CUSTOMER INSTALLMENT PORTAL (TEST BUILD)

यस अपडेटमा Hamro Bazar वेबसाइटभित्र “किस्ता भुक्तानी” सार्वजनिक ग्राहक पेज थपिएको छ। ग्राहकले दर्ता मोबाइलमा Supabase SMS OTP लिएर Login गर्न, आफ्नै सम्झौता/किस्ता/भुक्तानी हेर्न र Transaction ID सहित भुक्तानी अनुरोध पठाउन सक्छ।

भुक्तानी सुरक्षा: ग्राहकको अनुरोध सधैँ Pending हुन्छ। ग्राहकले Paid/Approve गर्न सक्दैन। Admin Panel भित्रको पुरानै “भुक्तानी” भागबाट Admin ले बैंक/eSewa खातामा रकम आएको जाँचेर मात्र Approve/Reject गर्छ। Approve भएपछि मात्र किस्ता हिसाब अपडेट हुन्छ।

लागू गर्ने क्रम (TEST SUPABASE मात्र):
1. हालको Test Netlify र Supabase को backup राख्नुहोस्। Original Hamro Bazar 2 production मा deploy नगर्नुहोस्।
2. ZIP भित्रको HB_IMS_CUSTOMER_PORTAL_SMS_OTP_SETUP.sql लाई Test Supabase SQL Editor मा चलाउनुहोस्। Error आएमा Deploy नगर्नुहोस्।
3. Supabase Dashboard → Authentication → Providers → Phone/SMS मा SMS provider configure गर्नुहोस्। Provider credentials गोप्य Secrets मा मात्र राख्नुहोस्; HTML मा नराख्नुहोस्। OTP delivery को provider शुल्क/नेपाल नम्बर support provider सँग पुष्टि गर्नुहोस्।
4. Test Netlify मा index.html deploy गर्नुहोस्।
5. Admin ले HB-IMS ग्राहकको मोबाइल नम्बर देश कोडसहित मिलेको छ र एउटै नम्बर दोहोरिएको छैन भनी जाँच गर्नुहोस्। ग्राहकले SMS OTP verify गरेपछि मात्र सोही नम्बरको customer record खुल्छ।
6. Test ग्राहकबाट login, own-record isolation, payment request, Admin approval/rejection परीक्षण गर्नुहोस्।

सीमा: SMS provider credentials उपलब्ध नभएकाले ZIP बाट आफैँ SMS पठाउन सकिँदैन। यो package SMS OTP integration-ready हो; provider configure नगरेसम्म OTP सक्रिय हुँदैन। eSewa/Bank QR भुक्तानी स्वतः settlement/API verification होइन—ग्राहकले Transaction ID पठाउँछ र Admin ले वास्तविक खातामा रकम जाँचेर निर्णय गर्छ।

यस अपडेटले पुराना उत्पादन, अर्डर, KYC, Lucky Spin, Admin functions र HB-IMS records हटाउने/overwrite गर्ने उद्देश्य राख्दैन।
