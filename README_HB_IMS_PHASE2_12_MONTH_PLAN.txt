HAMRO BAZAR 2 – HB-IMS 12-MONTH INSTALLMENT UPDATE

यो अपडेट HAMRO_BAZAR_HB_IMS_Customer_Save_Fix_PATCHED.zip को मौजुदा index.html र SQL फाइलहरूलाई आधार मानेर तयार गरिएको हो। पुराना project files हटाइएको छैन।

यस चरणमा गरिएको UI/logic update:
1. नयाँ किस्ता सम्झौतामा नगद मूल्य राख्दा अग्रिम रकम स्वतः ५०% गणना हुन्छ।
2. अग्रिम रकमको field Admin ले गल्तीले फरक राख्न नसकोस् भनेर read-only गरिएको छ।
3. किस्ता संख्या १२ महिनामा निश्चित गरिएको छ।
4. बाँकी ५०% रकम १२ मासिक किस्तामा बाँडिन्छ; अन्तिम किस्तामा rounding फरक समायोजन हुन्छ।
5. पहिलेबाट सुरक्षित भएका ग्राहक, उपकरण, सम्झौता, किस्ता, भुक्तानी, KYC, उत्पादन, अर्डर, Lucky Spin वा अन्य रेकर्डलाई migration वा delete गर्ने कुनै SQL यस चरणमा थपिएको छैन।

महत्त्वपूर्ण Device Management सीमा:
- यस ZIP मा Android/Windows लाई वास्तवमै remote lock/unlock गर्ने OEM/MDM connector थपिएको छैन।
- हालको HB-IMS Phase 1 ले management_verified=false र lock_eligible=false राख्छ; यसले lock command पठाउँदैन।
- Factory Reset वा Windows reinstall पछि पुनः enrollment को ग्यारेन्टी गर्न Android Enterprise Zero-touch / Samsung Knox वा Windows Autopilot / Microsoft Intune जस्ता आधिकारिक सेवा, योग्य device enrollment, tenant/account र vendor setup आवश्यक हुन्छ।
- त्यसैले यस ZIP लाई deploy गरेपछि वास्तविक device lock उपलब्ध भयो भनेर नमान्नुहोस्। अर्को चरणमा ग्राहकको लिखित सहमति, वैध MDM enrollment र vendor/server integration सहित छुट्टै परीक्षण गर्नुपर्छ।
- ग्राहकको किस्ता ढिलाइका आधारमा कुनै लुकेको/अनधिकृत lock वा remote wipe प्रयोग नगर्नुहोस्। सम्झौता, पूर्वसूचना र लागू कानुनअनुसार मात्र व्यवस्थापन गर्नुपर्छ।

DEPLOY / DATABASE SAFETY:
1. हालको live Netlify deploy र Supabase database को backup/export सुरक्षित राख्नुहोस्।
2. यो ZIP को hb_work/index.html लाई project root को index.html का रूपमा प्रयोग गर्नुहोस्; ZIP भित्रको hb_work folder लाई site root भन्दा माथि राखेर deploy नगर्नुहोस्।
3. यस १२-महिने UI update का लागि नयाँ SQL migration आवश्यक छैन।
4. यस ZIP मा पहिलेबाट रहेको HB_IMS_Admin_Security_Payments_Upgrade.sql यदि अझै चलाइएको छैन भने मात्र त्यसको README अनुसार backup पछि चलाउनुहोस्; पहिले नै सफलतापूर्वक चलाइएको छ भने अनावश्यक रूपमा फेरि migration चलाउनु पर्दैन।
5. पहिले test environment मा एउटा नयाँ test customer/device/contract बनाएर ५०% अग्रिम, १२ किस्ता, अन्तिम किस्ताको rounding र payment approval परीक्षण गर्नुहोस्।
6. पुराना सम्झौता/ग्राहकलाई स्वतः १२ महिनामा परिवर्तन गरिएको छैन; नयाँ सम्झौतामा मात्र १२ महिनाको नियम लागू हुन्छ।

TEST STATUS:
- Static HTML/JavaScript syntax जाँच गर्नुपर्नेछ; live Netlify/Supabase deployment वा real payment/device MDM end-to-end test गरिएको छैन।


अतिरिक्त Admin Delete Records Update:
- सम्झौता तथा भुक्तानी सूचीमा छुट्टाछुट्टै Delete नियन्त्रण थपिएको छ।
- यसका लागि HB_IMS_ADMIN_DELETE_RECORDS_UPGRADE.sql migration छुट्टै चलाउनुपर्छ।
- SQL migration नचलाएसम्म नयाँ Delete बटन प्रयोग नगर्नुहोस्।
- Confirmed payment हटाउँदा सोही किस्ताको paid amount reversal हुन्छ; confirmed payment बाँकी रहँदा contract delete रोकिन्छ।
