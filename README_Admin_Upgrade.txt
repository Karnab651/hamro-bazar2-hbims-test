HAMRO BAZAR – EMAIL OTP (10 MINUTES) + KYC ADMIN UPGRADE

यो ZIP तपाईंले पठाउनुभएको HAMRO_BAZAR_KYC_Profile_Security_Deploy.zip बाटै सम्पादन गरिएको हो। मूल वेबसाइटका बाँकी फाइल र SQL migrations कायम राखिएका छन्।

नयाँ परिवर्तन:
- ग्राहक दर्ता फारम सरल: नाम, मोबाइल, इमेल र पासवर्ड मात्र।
- दर्तापछि इमेलमा ६ अङ्कको OTP; सही OTP राखेपछि मात्र खाता सक्रिय।
- OTP पुनः पठाउने विकल्प।
- नागरिकता नम्बर, जन्ममिति, ठेगाना, प्रोफाइल फोटो र नागरिकताको फोटो खाता बनेपछि आवश्यक पर्दा ग्राहक प्रोफाइलबाट थप्न सकिन्छ।
- ग्राहकको निजी KYC फोटो customer-identity private bucket मै रहनेछन्।
- customer_profiles को वास्तविक schema मा नभएका email/email_verified_at columns लेख्ने/पढ्ने त्रुटि हटाइएको छ।
- पुराना ग्राहकका Login, Admin, Orders, Products र Lucky Draw का मूल फाइलहरू कायम छन्।

अत्यावश्यक Supabase सेटअप (एकपटक):
1. Supabase Dashboard → Authentication → Providers → Email मा Email provider Enabled राख्नुहोस्।
2. Authentication → URL Configuration मा आफ्नो Netlify Site URL र Redirect URL allowlist जाँच्नुहोस्।
3. Authentication → Emails → Confirm signup को Email Template खोल्नुहोस्। Confirmation link को सट्टा OTP देखाउने template प्रयोग गर्नुहोस्: तपाईंको इमेलमा आएको कोड: {{ .Token }} । {{ .ConfirmationURL }} link template नराख्नुहोस्।
4. Authentication → Settings / Rate Limits नजिकको Email OTP expiry setting मा 600 seconds (10 minutes) राख्नुहोस्। Dashboard मा नाम/स्थान फरक देखिएमा Supabase Auth settings भित्र OTP expiry खोज्नुहोस्।
5. Save गरेपछि आफ्नै test email बाट परीक्षण गर्नुहोस्: signup → OTP email → OTP submit → customer account. OTP 10 मिनутаपछि хугацаा सकिनुपर्छ।

महत्त्वपूर्ण: ZIP ले Supabase Dashboard का सेटिङ आफैँ परिवर्तन गर्न सक्दैन। माथिका Supabase Email Template र OTP expiry (600 seconds) सेटिङ नगरी OTP flow चल्दैन वा लिंक इमेल आउन सक्छ। OTP expiry 600 seconds Supabase Auth configuration मा लागू गर्नुपर्छ; frontend ले आफैँ expiry enforce गरेको दाबी गर्दैन।

DEPLOY:
1. हालको Netlify Deploy सुरक्षित राख्नुहोस्।
2. ZIP Extract गर्नुहोस्।
3. index.html भएको root folder Netlify → Deploys → Deploy manually मा upload गर्नुहोस्।
4. पहिले test email बाट मात्र परीक्षण गर्नुहोस्। पुराना ग्राहकले आफ्नो पुरानै email/password बाट Login गर्नुपर्छ; उनीहरूलाई फेरि signup नगराउनुहोस्।

SECURITY / LIMITS:
- OTP पुष्टि इमेल ठेगानामा पहुँच प्रमाणित गर्ने हो; व्यक्तिको वास्तविक पहिचान वा नागरिकता प्रमाणित गर्दैन।
- OTP 6 digit हो; 10-minute expiry Supabase Dashboard setting मा निर्भर छ।
- सार्वजनिक HTML मा service_role key वा SMTP password नराख्नुहोस्।
- यो package static code syntax check गरिएको हो; live Supabase/Netlify environment मा deploy वा end-to-end test गरिएको छैन।
- नागरिकता/प्रोफाइल फोटो optional signup पछिको चरणमा छन्; Admin KYC review का लागि ग्राहकले पछि upload गर्न सक्छ।


ADDITIONAL CATALOG / ADMIN FOLDER UPDATE:
- Admin product form now supports Laptop, Desktop Computer, All-in-One PC, Mini PC and Mobile, with Company/Brand and Series fields.
- Customers can filter products by main category, company and series.
- Existing products can be edited and reclassified from the Admin product list; the product row and its images are retained.
- Admin sections are grouped into collapsible folders; KYC records are grouped into Pending, Verified and Rejected folders. Browser-local saved bills are shown in their own folder and can be deleted individually by Admin.
- Run catalog_admin_folders_upgrade.sql once in Supabase SQL Editor before using Company/Series fields.
- This migration adds nullable columns and reinforces the existing configured Admin-only products policy; it does not delete any data.

IMPORTANT:
- This ZIP has not been deployed or tested against the live Supabase project.
- Customer Auth-account deletion is not included: deleting only a profile row would leave the Supabase Auth login active. A safe full account deletion requires a server-side Edge Function using service-role credentials.
- Cloud order records and browser-local bills are distinct. This update does not claim to import local bills from other devices.
- Existing Admin UID remains unchanged: ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be.
