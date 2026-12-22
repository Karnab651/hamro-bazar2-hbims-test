HAMRO BAZAR 2 + HB-IMS — MASTER TEST PACKAGE
FACEBOOK PRODUCT PREVIEW: NETLIFY BUILD DEPLOY EDITION
====================================================

यो ZIP अघिल्लो cumulative Master ZIP कै आधारमा तयार गरिएको हो। पुराना HB-IMS,
Hamro Bazar catalog, account number, reminder, support contacts लगायतका फाइलहरू
जस्ताको तस्तै राखिएका छन्। Facebook Product Preview को Function deployment
configuration र share flow मात्र सुधारिएको छ।

FACEBOOK SHARE मा के आउँछ?
---------------------------
- चयन गरिएको उत्पादनको नाम
- मूल्य
- पहिलो उपलब्ध HTTPS उत्पादन फोटो
- उत्पादनको आफ्नै पेजको लिंक

प्राविधिक सुधार:
- netlify/functions/product-share.js ले server-rendered Open Graph metadata दिन्छ।
- वेबसाइटको Share बटनले उत्पादनको नाम, मूल्य, विवरण, फोटो URL र product URL Function मा पठाउँछ।
- यस Preview का लागि Supabase URL/anon key Environment Variables वा SQL migration आवश्यक छैन।
- netlify.toml ले Functions directory स्पष्ट रूपमा netlify/functions तोकेको छ।

महत्त्वपूर्ण: मोबाइलबाट ZIP लाई सिधै “Drop files to deploy” मा राख्दा Netlify ले
manual static deploy गर्न सक्छ; यस्तो अवस्थामा Functions bundle/build नहुन सक्छ।
त्यसैले यस ZIP लाई Functions सहित प्रकाशित गर्न Git-connected build (सिफारिस),
वा Netlify CLI/API बाट build गरेर deploy गर्नुपर्छ। Drag-and-drop static upload लाई
Function deploy भएको प्रमाण नमान्नुहोस्।

सिफारिस गरिएको सुरक्षित Deploy प्रक्रिया (TEST SITE मात्र):
1. ZIP लाई फोन/कम्प्युटरमा Extract गर्नुहोस्।
2. Extract भएको सम्पूर्ण project folder लाई GitHub repository मा upload गर्नुहोस्
   (सबै फाइल र netlify/functions/product-share.js सहित; ZIP लाई फेरि ZIP नगर्नुहोस्)।
3. Netlify Dashboard → Add new project / Import from Git → GitHub छान्नुहोस्।
4. नयाँ वा छुट्टै TEST site मात्र छान्नुहोस्। Original Hamro Bazar 2 site नछान्नुहोस्।
5. Base directory खाली/root, Build command खाली, Publish directory `.` राख्नुहोस्।
   netlify.toml ले Functions directory `netlify/functions` सेट गर्छ।
6. Deploy भएपछि Deploy log मा Functions build भएको छ कि जाँच्नुहोस्।
7. `https://YOUR-TEST-SITE/.netlify/functions/product-share?id=demo&name=Preview%20Test&price=Rs%20100&description=Test&image=https%3A%2F%2F...&url=https%3A%2F%2FYOUR-TEST-SITE%2F` जस्तो URL बाट function response जाँच्नुहोस्।
8. त्यसपछि मात्र वेबसाइटबाट Facebook Share परीक्षण गर्नुहोस्।

यदि GitHub प्रयोग गर्न चाहनुहुन्न भने Netlify CLI/API बाट Function bundle सहित deploy
गर्न सकिन्छ; सामान्य ZIP drag-and-drop मात्रले त्यो काम सुनिश्चित गर्दैन।

सुरक्षा/डेटा:
- कुनै SQL चलाउनुपर्ने छैन।
- कुनै Supabase service_role key आवश्यक छैन।
- Function ले URL बाट आएको public product metadata मात्र HTML meta tags मा राख्छ।
- फोटो Facebook crawler ले पहुँच गर्न सक्ने सार्वजनिक HTTPS URL हुनुपर्छ।
- Facebook ले पुरानो cache देखाएमा Sharing Debugger बाट Scrape Again गर्नुहोस्।
- Direct Facebook Page publishing (Graph API) यसमा समावेश छैन।

परीक्षण स्थिति:
- JavaScript syntax र ZIP integrity स्थानीय रूपमा जाँच्नुहोस्।
- Netlify build, Function live response र Facebook crawler preview deploy भएपछि मात्र प्रमाणित हुन्छ।
- Original production site मा deploy नगर्नुहोस्; प्रयोगकर्ताको स्पष्ट स्वीकृतिपछि मात्र।
