# Embroidery Network — पूरा प्रोजेक्ट पैकेज

इस पैकेज में वेबसाइट का फ्रंटएंड, Supabase डेटाबेस स्कीमा और सुरक्षित पेमेंट बैकएंड के शुरुआती Edge Functions हैं।

## अभी क्या शामिल है
- हिन्दी + ગુજરાતી responsive website और संस्थापक की फोटो
- कारीगर प्रोफाइल / मशीन कौशल / अनुभव / फोटो-वीडियो fields
- फैक्ट्री मालिक प्रोफाइल
- मशीन Head, एरिया, सैलरी, ऑपरेटर संख्या और लोकेशन वाली vacancy schema
- Supabase SQL: profiles, jobs, membership, RLS policies
- Razorpay order create + payment signature verification Edge Functions
- 3 घंटे trial और worker ₹25 / employer ₹100 annual plan configuration

## महत्वपूर्ण: अभी live payment/login नहीं
यह source-code starter है, live service नहीं। वास्तविक फोन OTP login, form save, file upload और payment चालू करने के लिए अपने Supabase और Razorpay accounts के project keys/secrets जोड़कर deploy करना होगा। कोई secret key HTML या GitHub repository में न डालें।

## Setup का सरल क्रम
1. Supabase पर नया project बनाएँ।
2. SQL Editor में `supabase/schema.sql` चलाएँ।
3. Supabase Storage में `profile-media` नाम का private bucket बनाएँ।
4. `supabase/functions` की Edge Functions deploy करें।
5. Supabase project URL और anon key को सुरक्षित frontend config में जोड़ें।
6. Razorpay account/KYC पूरा करें और API Key ID/Secret को Supabase Edge Function secrets में रखें।
7. Razorpay webhook को `payment.captured` event पर configure करें और webhook secret Edge Function secret में रखें।
8. Razorpay account में annual recurring plans/UPI AutoPay की eligibility और mandate flow approve होने के बाद ही annual auto-debit enable करें।

## 3 घंटे ट्रायल और ऑटो-रिन्यूअल
Trial अवधि app/backend में server timestamp से लागू होनी चाहिए। सालाना auto-debit के लिए सदस्य को अलग से UPI mandate/AutoPay की स्पष्ट सहमति देनी होगी। केवल QR scan या साधारण UPI payment से recurring debit की अनुमति नहीं मिलती। सदस्य को mandate cancel करने का तरीका भी दिखाएँ।

## GitHub Pages
GitHub Pages केवल static `public` साइट होस्ट करेगा। Database/auth/payment functions Supabase पर चलेंगे। `public` folder की सामग्री GitHub repo के root में upload करें।
