// Collects the folder-icon library into ui/icons.json. Run: npm run icons
// Line format: file | name shown | words that suggest it (besides the name) | colour, when not the brand's own
import fs from 'node:fs';

const BRANDS = {
  'الذكاء الاصطناعي': `claude|Claude|كلود,claude code
openai|ChatGPT|شات جي بي تي,جي بي تي,gpt,chat gpt,openai|#0F8F70
googlegemini|Gemini|جيميني,جمناي
githubcopilot|Copilot|كوبايلوت
perplexity|Perplexity|بيربلكستي
deepseek|DeepSeek|ديب سيك
mistralai|Mistral|ميسترال
ollama|Ollama|اولاما
huggingface|Hugging Face|huggingface
cursor|Cursor|كيرسر
suno|Suno|سونو
elevenlabs|ElevenLabs|eleven labs`,
  'تواصل': `discord|Discord|ديسكورد,دسكورد
whatsapp|WhatsApp|واتساب,واتس اب,واتس
telegram|Telegram|تيليجرام,تلجرام,تليجرام,تيليغرام
messenger|Messenger|ماسنجر
instagram|Instagram|انستغرام,انستجرام,انستا,insta
facebook|Facebook|فيسبوك,فيس بوك,فيس
tiktok|TikTok|تيك توك,تيكتوك
snapchat|Snapchat|سناب,سناب شات
x|X|تويتر,twitter
linkedin|LinkedIn|لينكد ان,لينكدان
youtube|YouTube|يوتيوب
pinterest|Pinterest|بنترست
reddit|Reddit|ريديت
twitch|Twitch|تويتش
signal|Signal|سيجنال
zoom|Zoom|زوم
slack|Slack|سلاك
gmail|Gmail|جيميل`,
  'تصميم وعمارة': `autocad|AutoCAD|اوتوكاد,اوتو كاد,dwg,cad
autodeskrevit|Revit|ريفيت,rvt
sketchup|SketchUp|سكتش اب,سكتشاب,skp
autodesk|Autodesk|اوتودسك,3ds max,civil 3d
blender|Blender|بلندر
rhinoceros|Rhino|راينو
cinema4d|Cinema 4D|سينما فور دي,c4d
unrealengine|Unreal Engine|unreal
adobephotoshop|Photoshop|فوتوشوب,psd
adobeillustrator|Illustrator|اليستريتور
adobepremierepro|Premiere Pro|بريمير,premiere
adobeaftereffects|After Effects|افتر افكت,افتر
adobelightroom|Lightroom|لايت روم
adobeindesign|InDesign|انديزاين
adobe|Adobe|ادوبي
canva|Canva|كانفا
figma|Figma|فيجما
davinciresolve|DaVinci Resolve|دافنشي,davinci
obsstudio|OBS|obs studio
audacity|Audacity|`,
  'مكتب ودراسة': `microsoftword|Word|وورد
microsoftexcel|Excel|اكسل,إكسل
microsoftpowerpoint|PowerPoint|بوربوينت,باوربوينت
microsoftonedrive|OneDrive|ون درايف
microsoftteams|Teams|تيمز
microsoft|Microsoft|مايكروسوفت,office,اوفيس|#0078D4
googledrive|Google Drive|جوجل درايف,قوقل درايف
googledocs|Google Docs|
googlesheets|Google Sheets|
googleclassroom|Classroom|كلاس روم
google|Google|جوجل,قوقل
notion|Notion|نوشن
obsidian|Obsidian|اوبسيديان
trello|Trello|تريلو
dropbox|Dropbox|دروب بوكس
adobeacrobatreader|Acrobat|اكروبات
zotero|Zotero|زوتيرو
udemy|Udemy|يوديمي
coursera|Coursera|كورسيرا
duolingo|Duolingo|دولينجو
wikipedia|Wikipedia|ويكيبيديا`,
  'برمجة': `github|GitHub|جيت هب
gitlab|GitLab|
visualstudiocode|VS Code|vscode
python|Python|بايثون
javascript|JavaScript|جافاسكربت,js
typescript|TypeScript|
html5|HTML|
react|React|رياكت
nodedotjs|Node.js|node,nodejs
flutter|Flutter|فلاتر
dart|Dart|
openjdk|Java|جافا
php|PHP|
laravel|Laravel|لارافيل
rust|Rust|
cplusplus|C++|cpp
firebase|Firebase|فايربيس
supabase|Supabase|سوبابيس
mysql|MySQL|
docker|Docker|دوكر
wordpress|WordPress|ووردبريس
androidstudio|Android Studio|
arduino|Arduino|اردوينو
raspberrypi|Raspberry Pi|`,
  'ألعاب وترفيه': `steam|Steam|ستيم
epicgames|Epic Games|epic
playstation|PlayStation|بلايستيشن,ps4,ps5
xbox|Xbox|اكس بوكس
roblox|Roblox|روبلوكس
minecraft|Minecraft|ماين كرافت,ماينكرافت
ea|EA|ea sports,fifa,فيفا
ubisoft|Ubisoft|
unity|Unity|يونيتي
netflix|Netflix|نتفلكس,نتفليكس
spotify|Spotify|سبوتيفاي
soundcloud|SoundCloud|ساوند كلاود
vlcmediaplayer|VLC|`,
  'أجهزة وأنظمة': `windows|Windows|ويندوز
apple|Apple|ابل,ايفون,iphone,icloud|#4B5358
android|Android|اندرويد
samsung|Samsung|سامسونج
xiaomi|Xiaomi|شاومي
huawei|Huawei|هواوي
linux|Linux|لينكس
nvidia|NVIDIA|
googlechrome|Chrome|كروم
qbittorrent|qBittorrent|torrent,تورنت
7zip|7-Zip|7zip
paypal|PayPal|باي بال
amazon|Amazon|امازون
shopify|Shopify|شوبيفاي`,
};
const GENERAL = {
  'رموز عامة': `image|صور|الصور,photos,pictures,images|#127C78
camera|كاميرا|تصوير,camera,dcim|#127C78
film|أفلام|فيلم,movies,فيديو,فيديوهات,videos,video|#6B4BA3
clapperboard|مونتاج|editing,مشاهد|#6B4BA3
music|موسيقى|اغاني,أغاني,music,صوتيات|#B0407A
mic|تسجيلات|تسجيل,records,recordings,podcast,بودكاست|#B0407A
file-text|مستندات|وثائق,documents,docs|#2B5FAE
book-open|كتب|كتاب,books,مكتبة|#8A5A2B
moon-star|إسلاميات|قرآن,القران,اسلامي,دينية,quran,اذكار|#1F6B4A
graduation-cap|دراسة|جامعة,الجامعة,كلية,محاضرات,دورات,دورة,study,university,courses|#2B5FAE
school|مدرسة|المدرسة,school,واجبات|#B0681A
pencil-ruler|تصميم|تصاميم,design,designs|#B0407A
drafting-compass|هندسة|مخططات,رسومات هندسية,engineering,drawings|#24617F
building-2|مشاريع معمارية|معماري,عمارة,architecture,مباني,buildings|#24617F
house|البيت|بيت,منزل,home,house|#B0681A
users|عائلة|العائلة,family,اهل|#C24A3A
baby|أطفال|الاولاد,kids,اطفال|#D07A1C
heart|مفضلة|المفضلة,favorites,ذكريات,memories|#C23B4E
star|مهم|مهمة,important,هام|#C28A00
briefcase|عمل|العمل,شغل,work,job|#4A5A66
building|شركة|الشركة,company,office,مكتب|#4A5A66
handshake|عملاء|زبائن,clients,customers|#1F7A6B
file-signature|عقود|عقد,contracts|#4A5A66
receipt|فواتير|فاتورة,invoices,bills,ايصالات|#3B7F45
wallet|مالية|فلوس,حسابات,money,finance,ميزانية|#3B7F45
chart-column|تقارير|تقرير,reports,احصائيات|#3B7F45
id-card|وثائق شخصية|هوية,جواز,جوازات,passport,personal,شخصي|#24617F
plane|سفر|رحلات,رحلة,travel,trips|#2380B5
map-pin|أماكن|خرائط,maps|#C24A3A
car|سيارة|سيارات,cars,car|#4A5A66
utensils|وصفات|طبخ,اكل,recipes,food|#D07A1C
stethoscope|صحة|طبي,تحاليل,health,medical|#2A8C8C
dumbbell|رياضة|sport,gym,تمارين|#4A5A66
gamepad-2|ألعاب|العاب,games,لعبة|#6B4BA3
code|برمجة|اكواد,code,projects,programming|#33517A
bot|ذكاء اصطناعي|الذكاء الاصطناعي,ai|#6B4BA3
globe|مواقع|موقع,website,web|#2380B5
download|تنزيلات|التنزيلات,downloads,تحميلات|#1F7A6B
archive|أرشيف|ارشيف,archive,قديم,old|#7A6A55
hard-drive|نسخ احتياطي|backup,نسخة احتياطية|#4A5A66
smartphone|هاتف|جوال,موبايل,نقال,phone,mobile|#4A5A66
printer|طباعة|print,للطباعة|#4A5A66
lock|سري|private,خصوصي|#33414A
trash-2|للحذف|مؤقت,temp,tmp|#8A3A32
lightbulb|أفكار|فكرة,ideas|#C28A00
shopping-cart|مشتريات|تسوق,shopping,متجر,store|#D07A1C
calendar|مواعيد|تقويم,calendar,جدول|#C24A3A
mail|بريد|رسائل,mail,email|#2380B5
type|خطوط|fonts,خط|#33414A
layers|خامات|textures,materials,قوالب,templates|#8A5A2B
box|مجسمات|موديلات,models,3d,blocks,بلوكات|#24617F
wrench|أدوات|tools,برامج,software,setup|#4A5A66
gift|مناسبات|عيد,زواج,عرس,wedding,events|#B0407A
leaf|طبيعة|حديقة,garden,nature,زراعة|#3B7F45`,
};

const nm = 'node_modules/';
const colours = {};
for (const [dir, file] of [['si-old', '_data/simple-icons.json'], ['simple-icons', 'data/simple-icons.json']]) {
  const raw = JSON.parse(fs.readFileSync(`${nm}${dir}/${file}`, 'utf8'));
  for (const i of raw.icons || raw) colours[i.slug || slugOf(i.title)] = '#' + i.hex;
}
function slugOf(t) {
  return t.toLowerCase().replace(/\+/g, 'plus').replace(/\./g, 'dot').replace(/&/g, 'and')
    .normalize('NFD').replace(/[^a-z0-9]/g, '');
}

const out = [];
const add = (groups, brand) => {
  for (const [group, text] of Object.entries(groups)) for (const line of text.split('\n')) {
    const [file, name, words, colour] = line.split('|');
    let svg;
    if (brand) {
      const src = [`${nm}simple-icons/icons/${file}.svg`, `${nm}si-old/icons/${file}.svg`].find((p) => fs.existsSync(p));
      if (!src) throw new Error('no logo: ' + file);
      svg = /<path[^>]*>/.exec(fs.readFileSync(src, 'utf8'))[0];
    } else {
      svg = fs.readFileSync(`${nm}lucide-static/icons/${file}.svg`, 'utf8').replace(/<!--.*?-->/s, '')
        .replace(/^[\s\S]*?<svg[\s\S]*?>/, '').replace('</svg>', '').replace(/\s+/g, ' ').trim();
    }
    const color = (colour || colours[file]);
    if (!/^#[0-9A-F]{6}$/i.test(color)) throw new Error('no colour: ' + file);
    out.push({ id: file, group, name, words: words ? words.split(',') : [], color, brand, svg });
  }
};
add(BRANDS, true);
add(GENERAL, false);
if (new Set(out.map((i) => i.id)).size !== out.length) throw new Error('an icon is listed twice');
fs.writeFileSync('ui/icons.json', JSON.stringify(out, null, 0).replace(/\},\{/g, '},\n{'));
console.log(out.length, 'icons,', fs.statSync('ui/icons.json').size, 'bytes');
