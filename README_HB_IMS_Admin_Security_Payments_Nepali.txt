HAMRO BAZAR – HB-IMS ADMIN SECURITY / PAYMENT APPROVAL UPDATE

यस ZIP मा रहेको index.html ले HB-IMS को Admin भागमा निम्न परिवर्तन गर्छ:
1) ग्राहक सुरक्षित भएपछि सूची Refresh असफल भए पनि Save सफल/असफलको वास्तविक सन्देश देखाउँछ।
2) HB-IMS सूची लोड नभए कुन तालिका पढ्न समस्या भयो भन्ने स्पष्ट सन्देश देखाउँछ।
3) Admin ले ग्राहक Archive र Restore गर्न सक्छ। खुला किस्ता सम्झौता भएको ग्राहक Archive हुँदैन।
4) स्थायी Delete का लागि Admin पुनः Login, ग्राहकको पूरा नाम र कारण अनिवार्य हुन्छ। उपकरण/सम्झौता इतिहास भएको ग्राहक स्थायी Delete हुँदैन; Archive मात्र गर्न सकिन्छ।
5) भुक्तानी रेकर्ड सुरुमा Pending हुन्छ। Admin ले बैंक/Wallet मा रकम आएको पुष्टि गरेर मात्र स्वीकृत गर्न सक्छ। स्वीकृत भएपछि किस्ताको बाँकी रकम र सम्झौताको अवस्था सर्भरमै एउटै transaction मा अपडेट हुन्छ। अस्वीकृतिको कारण सुरक्षित हुन्छ।
6) सबै Archive/Restore/Delete/Payment Review गतिविधि HB-IMS Audit Log मा लेखिन्छ।

अत्यन्त महत्वपूर्ण – लागू गर्ने क्रम:
A. पहिले Supabase SQL Editor खोल्नुहोस्।
B. यस ZIP भित्रको HB_IMS_Admin_Security_Payments_Upgrade.sql को सम्पूर्ण SQL कपी गरी SQL Editor मा Paste गर्नुहोस् र Run गर्नुहोस्।
C. SQL सफल भएपछि मात्र ZIP भित्रको hb_work/index.html लाई Netlify मा deploy गर्नुहोस्।
D. Deploy अघि हालको साइटको Backup राख्नुहोस्। यो ZIP ले अघिल्लो QR Interim ZIP को आधार र पुराना project files समेटेको छ।

सुरक्षा सीमा:
- SQL ले HB-IMS का नयाँ तालिका/फिल्ड/फङ्सन मात्र थप्छ। पुराना customers, orders, KYC, products, Lucky Spin तालिका परिवर्तन गर्दैन।
- स्थायी Delete जानाजानी सीमित छ: कुनै device वा contract इतिहास भएको ग्राहक Delete हुँदैन, ताकि किस्ता/भुक्तानी इतिहास नहराओस्।
- Admin ले रकम बैंक/Wallet मा आएको वास्तविक रूपमा जाँच्नुपर्छ। यो परिवर्तन आफैँले eSewa/Khalti/Fonepay API वा बैंक settlement जडान गर्दैन।
- ग्राहकको आफ्नै Login बाट भुक्तानी प्रमाण अपलोड गर्ने Customer Portal यस चरणमा समावेश छैन। अहिले Admin ले Pending रेकर्ड बनाई समीक्षा/स्वीकृति गर्छ।
- Device lock/MDM सक्रिय हुँदैन। Windows/Android/iPhone को format/reset पछिसमेत lock कायम रहने सुविधा आधिकारिक OEM/MDM enrollment बिना सुनिश्चित गर्न सकिँदैन।

यदि SQL Run गर्दा Error आयो भने Deploy नगर्नुहोस्। Error को पूरा Screenshot पठाउनुहोस्।
