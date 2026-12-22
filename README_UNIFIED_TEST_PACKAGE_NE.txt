HAMRO BAZAR 2 + HB-IMS — UNIFIED TEST PACKAGE

यो package परीक्षण/staging का लागि हो। index.html मा flexible अग्रिम रकम र ६/८/१२ महिनाको किस्ता UI सहितको पछिल्लो समीक्षा गरिएको build राखिएको छ।

महत्त्वपूर्ण:
- समीक्षा गरिएका Hamro Bazar 2 र HB-IMS HTML builds एउटै Supabase project URL मा जोडिएका छन्। त्यसैले तिनीहरू एउटै Supabase database project प्रयोग गर्न configure भएका छन्।
- साझा database भएकाले SQL चलाउनु अघि database + Storage backup अनिवार्य छ। SQL फाइलहरू सबै एकैपटक नचलाउनुहोस्।
- यो package ले live Supabase मा कुनै SQL चलाएको छैन र Netlify मा deploy गरेको छैन।
- Original Hamro Bazar 2 production site नछुनुहोस्। अलग test Netlify site मा मात्र deploy गर्नुहोस्।
- साक्षी/guarantor को छुट्टै KYC form र database persistence यस build मा छैन; थप काम बाँकी छ।
- वास्तविक Windows/Android remote lock सक्रिय छैन; MDM/vendor connector आवश्यक छ।
- विस्तृत जाँच `STATIC_REVIEW_AND_SAFE_TEST_STEPS.md` मा छ।
