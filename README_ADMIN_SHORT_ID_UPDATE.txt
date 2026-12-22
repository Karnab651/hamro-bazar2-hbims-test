HAMRO BAZAR 2 - ADMIN SHORT DISPLAY ID UPDATE

यो अपडेट तपाईंले पठाउनुभएको HAMRO_BAZAR_Social_Sharing_Upgrade.zip को index.html मा आधारित छ।

परिवर्तन:
- Admin व्यवस्थापनमा लामो Supabase UUID देखाउने ठाउँमा ८ अङ्कको छोटो Admin ID: 82519463 देखाइन्छ।
- वास्तविक Supabase Auth UUID कोडमा यथावत् राखिएको छ। Login, admin authorization, customer account separation र database सम्बन्धित user_id हरू परिवर्तन गरिएको छैन।
- UUID लाई ८ अङ्कमा रूपान्तरण वा प्रतिस्थापन गरिएको होइन; यो छुट्टै देखाउने/पहिचान गर्ने नम्बर मात्र हो।
- Facebook, WhatsApp र Messenger का पहिलेबाट रहेका product sharing बटन/फङ्सन हटाइएको वा फेरिएको छैन।

सुरक्षा र सीमा:
- हालको कोडमा एउटा निश्चित Admin UID मात्र अधिकृत छ। त्यसैले 82519463 अहिले यही Admin खाताको display number हो। बहु-Admin प्रणाली थप्दा प्रत्येक Admin का लागि database मा unique mapping बनाउनुपर्छ।
- यो परिवर्तनका लागि कुनै SQL चलाउनु पर्दैन।
- Supabase Auth ID, पासवर्ड वा account परिवर्तन गर्नु पर्दैन।

Deploy अघि:
1. हालको live साइट/ZIP को backup राख्नुहोस्।
2. Netlify credits उपलब्ध भएपछि ZIP को भित्री hb_work फोल्डरका सामग्री site root मा deploy गर्नुहोस् (index.html root मा हुनुपर्छ)।
3. Admin login गरेर Admin ID 82519463 देखिएको जाँच गर्नुहोस्।
4. Facebook, WhatsApp र Messenger product sharing बटनहरू परीक्षण गर्नुहोस्।

यो फाइल स्थानीय रूपमा कोड परिवर्तन गरेर तयार गरिएको हो; प्रयोगकर्ताको वास्तविक Netlify/Supabase परियोजनामा live परीक्षण गरिएको छैन।
