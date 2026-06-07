import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/app_state.dart';
import 'product_details_screen.dart';

class SmetikMessage {
  final String id;
  final String role; // 'user' or 'assistant'
  final String content;
  final String timestamp;

  SmetikMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
  });
}

class SmetikAssistantScreen extends StatefulWidget {
  final Product? currentProduct;

  const SmetikAssistantScreen({
    super.key,
    this.currentProduct,
  });

  @override
  State<SmetikAssistantScreen> createState() => _SmetikAssistantScreenState();
}

class _SmetikAssistantScreenState extends State<SmetikAssistantScreen> {
  final List<SmetikMessage> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSending = false;
  String _currentStatusText = '';
  List<String> _dynamicStatuses = [];
  Timer? _statusTimer;

  final List<Map<String, String>> _chipDetails = const [
    {'label': 'Skincare', 'query': 'Recommend Smetik skincare formulations and care routines'},
    {'label': 'Makeup', 'query': 'Tell me about the satin velvet hydrating makeup collections'},
    {'label': 'Hair Care', 'query': 'What organic hair therapy products do you recommend?'},
    {'label': 'Trending Products', 'query': 'What are the top trending luxury formulations right now?'},
    {'label': 'How to Order', 'query': 'How do I place my beauty order directly via WhatsApp?'},
  ];

  @override
  void initState() {
    super.initState();
    // Start with empty messages so the beautiful welcome screen is shown,
    // exactly like SmetikAssistant.tsx
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _triggerScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _getFormattedTime() {
    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  List<String> _generateDynamicStatuses(String query, List<Product> products) {
    final q = query.toLowerCase();
    
    // Check if they mentioned a specific product
    Product? mentionedProduct;
    for (var p in products) {
      if (q.contains(p.name.toLowerCase()) || q.contains(p.brand.toLowerCase())) {
        mentionedProduct = p;
        break;
      }
    }

    String mainSubject = "Beauty Concern";
    if (q.contains("skin") || q.contains("serum") || q.contains("moisturizer") || q.contains("acne") || q.contains("dry") || q.contains("oily") || q.contains("peel") || q.contains("cleanser")) {
      mainSubject = "Skin Care Routine";
    } else if (q.contains("makeup") || q.contains("lipstick") || q.contains("shades") || q.contains("powder") || q.contains("velvet")) {
      mainSubject = "Makeup Preference";
    } else if (q.contains("hair") || q.contains("scalp") || q.contains("shampoo") || q.contains("mask")) {
      mainSubject = "Hair Therapy Detail";
    } else if (q.contains("order") || q.contains("buy") || q.contains("whatsapp") || q.contains("price") || q.contains("delivery")) {
      mainSubject = "Order & Delivery Inquiry";
    }

    final steps = <String>[];

    if (mentionedProduct != null) {
      steps.add("Analyzing formulation of ${mentionedProduct.name}");
    } else {
      steps.add("Refining your $mainSubject");
    }

    if (mentionedProduct != null) {
      steps.add("Reviewing key luxury ingredients");
    } else if (mainSubject == "Skin Care Routine") {
      steps.add("Filtering through advanced skin serums");
    } else if (mainSubject == "Makeup Preference") {
      steps.add("Checking premium cosmetics in stock");
    } else if (mainSubject == "Hair Therapy Detail") {
      steps.add("Reviewing organic scalp treatments");
    } else if (mainSubject == "Order & Delivery Inquiry") {
      steps.add("Gathering active checkout prompts");
    } else {
      steps.add("Detailing Smetik boutique solutions");
    }

    if (mainSubject == "Skin Care Routine") {
      steps.add("Matching dermal properties & moisture levels");
    } else if (mainSubject == "Makeup Preference") {
      steps.add("Optimizing texture and pigment tone matching");
    } else if (mainSubject == "Order & Delivery Inquiry") {
      steps.add("Arranging WhatsApp routing options");
    } else if (mainSubject == "Hair Therapy Detail") {
      steps.add("Aligning hydration index and growth factors");
    } else {
      steps.add("Curating elite beauty protocols");
    }

    steps.add("Compiling beauty consultant advice");
    return steps;
  }

  // Exact reproduction of getLocalResponse from server.ts
  String _getLocalResponse(String query, Product? currentProduct) {
    final q = query.toLowerCase().trim();

    // A. Accusation
    final isAccusation = q.contains("fake") || q.contains("bot") || q.contains("template") || q.contains("static") || 
                         q.contains("not flexible") || q.contains("useless") || q.contains("not helping") || 
                         q.contains("broken") || q.contains("same message") || q.contains("repeating") || 
                         q.contains("repetitive") || q.contains("loop") || q.contains("are you real") || 
                         q.contains("only send") || q.contains("one message") || q.contains("can't help") || 
                         q.contains("human") || q.contains("stupid") || q.contains("dumb") || q.contains("respond well");

    if (isAccusation) {
      return "### I Hear You & Sincerely Apologize! 🌸\n\n"
             "I completely understand your frustration and you are 100% correct to call me out! Nobody likes to feel like they are talking to a rigid, repeating machine when they are looking for genuine beauty and self-care recommendations.\n\n"
             "**Here is exactly why this is happening:**\n"
             "Right now, our high-intelligence cloud AI servers are receiving a massive storm of custom beauty consultations from our community. Because our primary AI is heavily rate-limited under this load, the application has instantly switched me over to Smetik's **Boutique Fallback Engine** to ensure you are never ignored.\n\n"
             "While I am running on this lightweight mode, I have full knowledge of our curated formulations and can absolutely still guide you personally.\n\n"
             "**Let's restart on a fresh, helpful note. Tell me:**\n"
             "1. 💧 Do you have **dry skin**, **oily pores**, or **acne breakout concerns**?\n"
             "2. 🌿 Are you struggling with hair issues like **frizz**, **dryness**, or **split ends**?\n"
             "3. 💄 Are you looking for makeup advice like long-lasting lipsticks or translucent powders?\n"
             "4. 📞 Do you want to text our live retail team directly at **0714300535** on WhatsApp for 1-on-1 human consultation and fast shipping inside Tanzania?\n\n"
             "I am ready to help you with whichever path you choose! Let's build your perfect self-care routine.";
    }

    // A2. Founder
    final isFounderQuery = q.contains("founder") || q.contains("wisman") || q.contains("wilbard") || 
                           q.contains("visionary") || q.contains("creator") || q.contains("owner") || 
                           q.contains("who built") || q.contains("who designed") || q.contains("who made");

    if (isFounderQuery) {
      return "### Our Founder & Visionary: Wisman Wilbard 🌟\n\n"
             "Smetik was established under the leadership of **Wisman Wilbard**, a pioneer dedicated to elevating organic cosmetic beauty products and professional personalized consultations across Tanzania.\n\n"
             "**Wisman Wilbard's Care Philosophy:**\n"
             "* 🌿 **Premium Organo-Botanicals:** He selects only high-efficacy, clean active ingredients (like Centella Asiatica, Aloe, and Turkish Rose) that support skin barriers without synthetic irritation.\n"
             "* 📞 **Human-to-Human Consultation:** Wisman believes customer care should always feel warm, personalized, and supportive. Smetik bypasses traditional signups to connect you directly with expert advisors on WhatsApp (**0714300535**).\n"
             "* 📦 **Excellent Delivery Standards:** All items in our catalog are fully verified. Our regional logistics ship directly to Mwanza, Arusha, Dodoma, Zanzibar, and Dar es Salaam with speed.\n\n"
             "Whether you are seeking customized routine maps or order finalization, Smetik delivers under Wisman’s pristine standard of luxury self-care!";
    }

    // B. Specific Product Details
    final isProductDetailQuery = q.contains("how to use") || q.contains("apply") || q.contains("ingredients") || 
                                 q.contains("detail") || q.contains("tell me more") || q.contains("instruct") || 
                                 q.contains("usage") || q.contains("how do i") || q.contains("use this");

    if (currentProduct != null && isProductDetailQuery) {
      String response = "### Sparking Elegance with ${currentProduct.name} ✨\n\n"
          "The **${currentProduct.name}** by *${currentProduct.brand}* is one of our most refined formulations in the **${currentProduct.category}** collection, curated specifically for premium skin and hair radiance. It is available in stock for **${currentProduct.price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (match) => '${match[1]},')} TZS**.\n\n";
      
      if (currentProduct.description.isNotEmpty) {
        response += "**Formulation Profile:**\n${currentProduct.description}\n\n";
      }
      
      if (currentProduct.ingredients.isNotEmpty) {
        response += "**Key Active Ingredients:**\n${currentProduct.ingredients}\n\n";
      }
      
      if (currentProduct.usage.isNotEmpty) {
        response += "**Application Guidelines:**\n${currentProduct.usage}\n\n";
      }
      
      response += "---\n\n**Ready to Experience This Formulation?**\nSimply tap the **\"+\"** button to add it to your shopping cart and click **\"Order via WhatsApp\"** to instantly finalize with our retail concierge at **0714300535**!";
      return response;
    }

    // C. Love Or Thanks
    final isLoveOrThanks = q.contains("thank") || q.contains("thanks") || q.contains("awesome") || q.contains("perfect") || 
                           q.contains("cool") || q.contains("great") || q.contains("love") || q.contains("amazing") || 
                           q.contains("genius") || q.contains("sweet") || q.contains("nice") || q.contains("good") || 
                           q.contains("ok") || q.contains("okay") || q.contains("fine") || q.contains("yes") || 
                           q.contains("yeah") || q.contains("yep") || q.contains("sure") || q.contains("indeed") || 
                           q.contains("wow") || q.contains("superb") || q.contains("perfecto");

    if (isLoveOrThanks) {
      return "### You are so welcome! ✨\n\n"
             "It is an absolute pleasure to bring a touch of luxury to your self-care journey.\n\n"
             "If there is anything else you need—whether it is:\n"
             "- Correctly layering your **Retinol Glow Serum** in the evening\n"
             "- Finding the right hydrating shade in the **Satin Velvet Lipstick** collection\n"
             "- Learning how we safely package and deliver within hours via **WhatsApp (0714300535)**\n\n"
             "Just let me know! I am right here to make your experience smooth, elegant, and simple.";
    }

    // D. Greeting
    final isGreeting = q.contains("hello") || q.contains("hi") || q.contains("hey") || q.contains("greetings") || 
                       q.contains("smetik") || q.contains("who are you") || q.contains("help") || q.contains("recommend") ||
                       q.contains("habari") || q.contains("mambo") || q.contains("wasup") || q.contains("howdy");

    if (isGreeting) {
      return "### Welcome to Smetik Beauty Care! 🌿✨\n\n"
             "Hello! I am your Smetik Assistant. I am delighted to welcome you to our boutique collection of clean, botanical self-care formulations today.\n\n"
             "We specialize in high-efficacy, natural products across:\n"
             "- 🌸 **Premium Skincare** (Double-action facial cleansers and clarifying Retinol serums)\n"
             "- 🌿 **Advanced Hair Care** (Moroccan Argan, sweet almond oil, and deep Keratin)\n"
             "- 💄 **Clean Cosmetics** (Ultra-creamy velvet lipsticks and lightweight setting powders)\n"
             "- ✨ **Artisanal Fragrances** (Long-lasting, premium evening oil blends like Ambre Nuit)\n\n"
             "Is there a specific concern (like **dry skin**, **hair frizz**, or finding a **signature scent**) we can solve together?\n\n"
             "Feel free to ask me anything, or tap the **\"+\"** icon on your favorite products to place them in your Cart and choose **\"Order via WhatsApp\"** to message our boutique team directly at **0714300535**!";
    }

    // E. Well-being
    final isWellBeing = q.contains("how are you") || q.contains("how is it going") || q.contains("how's it going") || 
                        q.contains("are you ok") || q.contains("what's up") || q.contains("sup") || q.contains("how do you do");

    if (isWellBeing) {
      return "### I'm doing wonderfully, thank you for asking! 🌸\n\n"
             "I am feeling energized and ready to guide you to your best skin and hair days yet.\n\n"
             "How are you doing today? Let me know if you need help matching formulations to your skin type, discovering clean cosmetics, or coordinating with our secure WhatsApp order line at **0714300535**!";
    }

    // F. Negative
    final isNegative = q.contains(" no") || q == "no" || q.contains("nope") || q.contains("not really") || 
                       q.contains("incorrect") || q.contains("wrong") || q.contains("bad") || q.contains("never mind");

    if (isNegative) {
      return "### I understand completely. 🌿\n\n"
             "Let's pivot! I want to make sure your experience inside Smetik is exactly what you are looking for.\n\n"
             "Tell me, what are we hoping to achieve today? Are you looking for a particular gift, a deep reconstructive hair mask, or do you need assistance checking out with your current Cart?";
    }

    // G. Dry Skin
    final isDrySkin = q.contains("dry") || q.contains("hydrate") || q.contains("hydration") || q.contains("peeling") || 
                      q.contains("flak") || q.contains("dehydrated") || q.contains("moisturizer") || q.contains("moisturise") || 
                      q.contains("cream") || q.contains("dryness") || q.contains("lotion");

    if (isDrySkin) {
      return "### Rehydrating Dry, Flaky, or Thirsty Skin 💧\n\n"
             "To build 24-hour hydration, strengthen a dry outer barrier, and eliminate flaking, we recommend Smetik's advanced **Dry Skin Protocol**:\n\n"
             "1. **Gentle Amino Acid Facial Cleanser** (*32,000 TZS*)\n"
             "   - **Why you'll love it:** A low-pH cleansing wash formulated with comforting **Rosewater** and redness-calming **Licorice Root Extract**. It removes everyday dirt without stripping the essential moisture barrier.\n"
             "2. **Centella Soothing Body Lotion** (*38,000 TZS*)\n"
             "   - **Why you'll love it:** Fast-absorbing, lightweight, yet deeply nourishing. Packed with **Centella Asiatica** (Tiger Grass) and **3% Niacinamide** to lock in moisture, soothe dry patches, and calm skin irritation.\n\n"
             "**Practical Skincare Secret:**\n"
             "After washing your face or showering, pat gently with a clean towel and apply your moisturizers immediately while your skin is still slightly damp. This locks in the surface wetness and keeps your skin looking plump all day!\n\n"
             "Add these nourishing favorites to your Cart using the **\"+\"** buttons and tap **\"Order via WhatsApp\"** to arrange rapid boutique delivery!";
    }

    // Oily skin
    final isOilySkin = q.contains("oily") || q.contains("shine") || q.contains("sebum") || q.contains("greasy") || 
                       q.contains("matte") || q.contains("pore") || q.contains("pores") || q.contains("blackhead");

    if (isOilySkin) {
      return "### Mattifying Oily Skin & Blurring Pores ✨\n\n"
             "If your skin feels heavy with sebum by afternoon or you notice large pores on your forehead and nose, Smetik has the perfect clean solution:\n\n"
             "* **HD Flawless Setting Powder** (*35,000 TZS*)\n"
             "  - **The Power:** This translucent micro-milled powder uses clean **Silica** and calming **Evening Primrose Extract** to immediately absorb excess oils, lock in existing skincare, and visually blur your pore structure. It leaves a gorgeous, velvety, soft-focus matte finish.\n\n"
             "**Boutique Beauty Secret:**\n"
             "Refrain from scrubbing your face aggressively or using hot water to remove grease. Harsh washing strips too much oil, triggering your sebaceous glands to overcompensate by releasing *even more* oil! Stick to cool water and our low-pH **Amino Acid Cleanser**.\n\n"
             "Tap the **\"+\"** key on our HD Flawless Setting Powder, view your **Cart**, and tap **\"Order via WhatsApp\"** to try it!";
    }

    // Acne
    final isAcne = q.contains("acne") || q.contains("pimple") || q.contains("breakout") || q.contains("blemish") || 
                   q.contains("blackhead") || q.contains("spot") || q.contains("scar") || q.contains("clog") || 
                   q.contains("spots");

    if (isAcne) {
      return "### Clarifying Breakouts & Reducing Acne-Prone Skin Redness 🌿\n\n"
             "To dissolve pore-clogging debris, reduce angry redness, and accelerate skin cell replacement to fade post-breakout scars, we recommend Smetik's best seller:\n\n"
             "* **Retinol Glow Infusion Serum** (*45,000 TZS*)\n"
             "  - **How it transforms your skin:** Retinol is a high-efficacy Vitamin A derivative. Formulated at **0.5% Pure Retinol** inside a base of **Organic Aloe Vera** and **Hyaluronic Acid**, it purifies congested pores, regulates sebum, and rapidly reveals smooth, glowing skin.\n\n"
             "**Acne Recovery Regimen:**\n"
             "1. Cleanse gently with our low-pH **Amino Acid Cleanser** in the evening.\n"
             "2. Let skin dry completely, then pat 3 drops of **Retinol Glow Serum** onto your face (avoiding your eyes).\n"
             "3. Follow up with a light, non-comedogenic hydration shield (like Smetik's soothing **Centella Body Lotion**).\n"
             "4. *Crucial:* Always apply SPF during the day, as Retinol increases daytime sun sensitivity!\n\n"
             "Click the **\"+\"** key to place our Retinol Serum in your Cart and let our retail team dispatch one to you today!";
    }

    // Aging
    final isAging = q.contains("aging") || q.contains("wrinkle") || q.contains("fine line") || q.contains("collagen") || 
                    q.contains("sagging") || q.contains("mature") || q.contains("youth") || q.contains("firm") || 
                    q.contains("wrinkles") || q.contains("lines");

    if (isAging) {
      return "### Smoothing Fine Lines & Boosting Collagen Firmness ⏳\n\n"
             "To smooth out dry fine lines, renew mature texture, and restore healthy skin bounce:\n\n"
             "* **Retinol Glow Infusion Serum** (*45,000 TZS*)\n"
             "  - **The Magic:** A premium cocktail featuring **0.5% Pure Retinol** blended with **Organic Aloe Vera** and deeply plumping **Hyaluronic Acid**. It goes to work below the surface, signaling cellular renewal to smooth lines and return youthfulness.\n\n"
             "**How to Start:**\n"
             "If you are new to Retinol, introduce it slowly! Apply 3 drops only 2-3 times a week at night. Watch how your skin plumps up before building to nightly use.\n\n"
             "Experience a renewed, bouncy visage by placing Smetik's Retinol Serum in your Cart today!";
    }

    // Frizzy hair
    final isFrizzyHair = q.contains("frizz") || q.contains("frizzy") || q.contains("damaged") || q.contains("bleach") || 
                         q.contains("split end") || q.contains("tangle") || q.contains("dry hair") || q.contains("curl") || 
                         q.contains("coarse");

    if (isFrizzyHair) {
      return "### Taming Hair Frizz & Reconstructing Damaged Hair 🌿\n\n"
             "For rough, chemically altered, or dry, frizzy strands, Smetik is famous for our salon-grade hair therapy:\n\n"
             "* **Keratin Argan Nourishing Hair Mask** (*55,000 TZS*)\n"
             "  - **Why it is magic:** Combines pure **Moroccan Argan Oil**, hydrolyzed **Keratin protein**, and **Sweet Almond Oil**. It fills in microscopic gaps in damaged hair shafts, immediately sealing down the cuticle to tame frizz, increase elegance, and add magnificent silkiness.\n\n"
             "**The Smetik Hair Cleansing Method:**\n"
             "After shampooing, gently squeeze out any pooled water. Smooth a generous dollop of this luxurious mask from ears down to split ends. Wrap your hair in a warm, damp towel, leave it to penetrate for 10-15 minutes, and then rinse thoroughly with cool water.\n\n"
             "Add this best-seller to your Cart now with the **\"+\"** button and tap checkout to let us courier it to your home!";
    }

    // Hair growth
    final isHairGrowth = q.contains("shampoo") || q.contains("growth") || q.contains("shamp") || q.contains("hair growth") || 
                         q.contains("conditioner") || q.contains("bald") || q.contains("dandruff") || q.contains("hair");

    if (isHairGrowth) {
      return "### Fortifying Hair Bases & Rebuilding Lengths 🌱\n\n"
             "Thinning hair and slow growth are often caused by brittle strands snapping off prematurely. To stop shedding and promote healthy hair elasticity, we highly recommend:\n\n"
             "* **Keratin Argan Nourishing Hair Mask** (*55,000 TZS*)\n"
             "  - **Why it works:** Formulated with therapeutic **Rosemary Essential Oil**, **Pro-Vitamin B5**, and pure **Argan Oil** to deeply saturate porous hair follicles, making sure your lengths stay fortified, strong, and breakage-resistant as they grow.\n\n"
             "You can review this mask in the **Hair Care** tab inside your app, add it to your Cart, and we will package it up beautifully for you!";
    }

    // Makeup
    final isMakeup = q.contains("makeup") || q.contains("lipstick") || q.contains("powder") || q.contains("lips") || 
                     q.contains("gloss") || q.contains("shimmer") || q.contains("mascara") || q.contains("make up") || 
                     q.contains("shadow") || q.contains("cosmetic") || q.contains("cosmetics");

    if (isMakeup) {
      return "### Clean Makeup Masterpieces 💄✨\n\n"
             "Exude effortless, clean elegance with Smetik's high-pigment, dermo-verified cosmetics:\n\n"
             "1. **Satin Velvet Hydrating Lipstick** (*28,000 TZS*)\n"
             "   - **Formulation:** Ultra-creamy glide made with pure **Shea Butter**, **Carnauba Wax**, and **Vitamin E**. Leaves a velvet-satin finish that doesn't crease or dry out beautiful lips.\n"
             "2. **HD Flawless Setting Powder** (*35,000 TZS*)\n"
             "   - **Formulation:** Weightless, setting powder with premium **Silica** and calming **Evening Primrose Extract** to control skin shine, block sweat, and filter out pore lines for up to 12 hours.\n\n"
             "Select these dynamic makeup items using the **\"+\"** button in your catalog and check out via WhatsApp for Dar es Salaam same-day delivery!";
    }

    // Perfume
    final isPerfume = q.contains("perfume") || q.contains("scent") || q.contains("fragrance") || q.contains("smell") || 
                      q.contains("ambre") || q.contains("nuit") || q.contains("mist") || q.contains("cologne");

    if (isPerfume) {
      return "### Premium Artisanal Fragrance 🌙✨\n\n"
             "Experience Smetik’s premier evening scent profile, hand-crafted using organic Sugarcane Alcohol:\n\n"
             "* **Ambre Nuit Eau de Parfum** (*110,000 TZS*)\n"
             "  - **The Atmosphere:** A sophisticated, warm, and dark sensual journey blending rich **Amber Resin**, delicate **Turkish Rose Oil**, and bright **Bergamot Extract** with earthy patchouli. Truly a masterpiece that lingers on clothes for days.\n"
             "  - **Bespoke Perfume Tip:** Spritz on warm pulse areas (wrists, neckline, back of knees). Refrain from forcefully rubbing your wrists together, as this bruises the top notes and accelerates the dry-down trail!\n\n"
             "Add this luxury fragrance bottle to your Cart and checkout via WhatsApp (**0714300535**) to experience its spell.";
    }

    // Checkout / Order
    final isOrderOrDelivery = q.contains("order") || q.contains("buy") || q.contains("purchase") || q.contains("deliver") || 
                              q.contains("pay") || q.contains("whatsapp") || q.contains("price") || q.contains("tzs") || 
                              q.contains("tz") || q.contains("tanzania") || q.contains("location") || q.contains("near me") || 
                              q.contains("shop") || q.contains("store") || q.contains("where") || q.contains("shipping") ||
                              q.contains("price") || q.contains("cost") || q.contains("how to purchase");

    if (isOrderOrDelivery) {
      return "### Smetik Shopping & Rapid Tanzanian Delivery Guide 🚚⚡️\n\n"
             "Shopping with Smetik is simple, personal, and highly secure.\n\n"
             "**Here is exactly how ordering works without making complex accounts:**\n"
             "1. **Explore & Pick:** Browse Smetik's luxury categories and tap the **\"+\"** icon on items you love.\n"
             "2. **Open Cart:** Tap the **Cart** tab at the bottom to adjust item quantities.\n"
             "3. **Instantly Link:** Click **\"Order via WhatsApp\"**.\n"
             "4. **Finalize with a Human:** You will be linked automatically to our secure retail line **0714300535** on WhatsApp. Our beauty advisor will verify your delivery address and coordinate secure local payment (via M-Pesa, Tigopesa, Airtel Money, Halopesa, or Bank Transfer).\n\n"
             "**Dispatch times:**\n"
             "Same-day delivery inside Dar es Salaam, and swift courier shipping to any region inside Tanzania!\n\n"
             "Let me know if you would like me to detail any product price in our catalog.";
    }

    // Secrets / Tips / Fun
    final isTipsHelp = q.contains("joke") || q.contains("fun") || q.contains("tips") || q.contains("advise") || 
                       q.contains("advice") || q.contains("secret") || q.contains("tips") || q.contains("routine");

    if (isTipsHelp) {
      return "### A Smetik Skin Secret for You! 🤫✨\n\n"
             "Did you know that applying your skincare products in the correct order makes them up to 3 times more effective?\n\n"
             "Always follow the **\"Thin-to-Thick\" Formulation Rule**:\n"
             "1. Watery Cleansers & Essences (to prepare clean absorption).\n"
             "2. Advanced Concentrates & Serums (like Smetik's **Retinol Glow Serums**).\n"
             "3. Richer, oil-infused Creams or Body Lotions (like Smetik's soothing **Centella Body Lotion**) to seal everything in!\n\n"
             "*And if you wanted a fun beauty laugh:*\n"
             "Why did the cleanser break up with the facial scrub?\n"
             "Because it felt like the relationship was getting way too rough! 😂\n\n"
             "Let me know if you want me to advise which Smetik botanical is best for your current morning or night routine!";
    }

    // Default Fallback
    return "### How Can Smetik Assist Your Self-Care Today? 🌸\n\n"
           "I am Smetik's digital assistant. I can guide you through our luxury collections, share active botanical ingredients, and explain our quick WhatsApp checkout.\n\n"
           "**Tell me more about your beauty goals:**\n"
           "* How do I heal **dry skin** or minimize **large oily pores**?\n"
           "* What are the ingredients inside the **Retinol Silk Serum** or **Ambre Nuit perfume**?\n"
           "* Can I order a **Keratin Argan Hair Mask** for damaged strands?\n"
           "* Tell me how **deliveries and checkout** work on WhatsApp!\n\n"
           "*Note: Smetik is always active on WhatsApp at **0714300535** for 1-on-1 human consultations!*";
  }

  void _handleSendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final userMsg = SmetikMessage(
      id: "user-${DateTime.now().millisecondsSinceEpoch}",
      role: 'user',
      content: trimmed,
      timestamp: _getFormattedTime(),
    );

    setState(() {
      _messages.add(userMsg);
      _textController.clear();
      _isSending = true;
    });
    _triggerScroll();

    final allProds = Provider.of<AppState>(context, listen: false).products;
    _dynamicStatuses = _generateDynamicStatuses(trimmed, allProds);
    
    // Cycle loading status text
    int step = 0;
    _isSending = true;
    _currentStatusText = _dynamicStatuses[0];
    
    _statusTimer?.cancel();
    _statusTimer = Timer.periodic(const Duration(milliseconds: 1100), (timer) {
      if (step < _dynamicStatuses.length - 1) {
        step++;
        if (mounted) {
          setState(() {
            _currentStatusText = _dynamicStatuses[step];
          });
        }
      } else {
        timer.cancel();
      }
    });

    // Enforce perfect consultation pacing (3.4 seconds minimum delay)
    await Future.delayed(const Duration(milliseconds: 3400));
    _statusTimer?.cancel();

    final assistantText = _getLocalResponse(trimmed, widget.currentProduct);
    final assistantMsg = SmetikMessage(
      id: "assistant-${DateTime.now().millisecondsSinceEpoch}",
      role: 'assistant',
      content: assistantText,
      timestamp: _getFormattedTime(),
    );

    if (mounted) {
      setState(() {
        _messages.add(assistantMsg);
        _isSending = false;
      });
      _triggerScroll();
    }
  }

  // Look for product names inside the AI text to display compact recommendation cards
  List<Product> _detectProductsInString(String text, List<Product> allProducts) {
    final lower = text.toLowerCase();
    final detected = <Product>[];
    for (var p in allProducts) {
      // Direct lookups
      if (lower.contains(p.name.toLowerCase())) {
        detected.add(p);
      } else {
        // First 3 words lookup for abbreviated mentions
        final words = p.name.split(' ');
        if (words.length >= 3) {
          final abbr = words.sublist(0, 3).join(' ').toLowerCase();
          if (lower.contains(abbr)) {
            detected.add(p);
          }
        }
      }
    }
    // Limit to top 2 to keep spacing clean and bento box stylish
    return detected.toSet().toList().take(2).toList();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final allProducts = appState.products;

    return Scaffold(
      backgroundColor: const Color(0xffFAF9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            // Styled Avatar Frame
            Stack(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xffFAF5FF), Colors.white],
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xff845EC2).withOpacity(0.25)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 4,
                      )
                    ],
                  ),
                  child: const Center(
                    child: Icon(Icons.auto_awesome, color: Color(0xff845EC2), size: 18),
                  ),
                ),
                // Pulse Green Status Dot
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: const Color(0xff10B981),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            // Header Title Content
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Smetik Assistant',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff1F2937),
                  ),
                ),
                const SizedBox(height: 1.5),
                Text(
                  'AI Beauty & Care Consultant',
                  style: GoogleFonts.outfit(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade500,
                    letterSpacing: -0.1,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 14),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xffE6FDF4),
              border: Border.all(color: const Color(0xff059669).withOpacity(0.2)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'Available',
                style: GoogleFonts.outfit(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xff059669),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Color(0xff9CA3AF), size: 18),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Msg Area
          Expanded(
            child: _messages.isEmpty
                ? _buildWelcomeScreen()
                : ListView.builder(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                    itemCount: _messages.length + (_isSending ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _messages.length && _isSending) {
                        return _buildThinkingBubbles();
                      }
                      
                      final msg = _messages[index];
                      final isUser = msg.role == 'user';
                      final detectedProds = isUser ? <Product>[] : _detectProductsInString(msg.content, allProducts);

                      return _buildMessageRow(msg, isUser, detectedProds);
                    },
                  ),
          ),

          // Suggestion chips (Sticky bottom above input drawer)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: const Color(0xff845EC2).withOpacity(0.06))),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Text(
                    'HOW CAN I HELP YOU TODAY?',
                    style: GoogleFonts.outfit(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xff845EC2),
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                SizedBox(
                  height: 38,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _chipDetails.length,
                    itemBuilder: (context, idx) {
                      final item = _chipDetails[idx];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ActionChip(
                          elevation: 0,
                          pressElevation: 1,
                          backgroundColor: Colors.white,
                          side: BorderSide(color: const Color(0xff845EC2).withOpacity(0.12)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          label: Text(
                            '💄 ${item['label']!}',
                            style: GoogleFonts.outfit(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xff4B5563),
                            ),
                          ),
                          onPressed: () {
                            _handleSendMessage(item['query']!);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Input Drawer Area
          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 10,
              bottom: MediaQuery.of(context).padding.bottom + 10,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade100)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xffF9FAFB),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: TextField(
                      controller: _textController,
                      style: const TextStyle(fontSize: 11.5, color: Color(0xff1F2937)),
                      decoration: const InputDecoration(
                        hintText: 'Ask Smetik beauty consultant anything...',
                        hintStyle: TextStyle(color: Colors.grey, fontSize: 11),
                        border: InputBorder.none,
                      ),
                      onSubmitted: _handleSendMessage,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => _handleSendMessage(_textController.text),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xff845EC2),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xff845EC2).withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        )
                      ],
                    ),
                    child: const Center(
                      child: Icon(Icons.send_rounded, color: Colors.white, size: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeScreen() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xff845EC2).withOpacity(0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xffFAF5FF), Colors.white],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xff845EC2).withOpacity(0.2)),
                  ),
                  child: const Center(
                    child: Icon(Icons.auto_awesome, color: Color(0xff845EC2), size: 24),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Smetik Assistant',
                      style: GoogleFonts.outfit(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xff111827),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'PERSONAL BEAUTY & SKINCARE HELPER',
                      style: GoogleFonts.outfit(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade400,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: Color(0xffFAF5FF), height: 1),
            const SizedBox(height: 16),
            Text(
              'I CAN HELP YOU:',
              style: GoogleFonts.outfit(
                fontSize: 8.5,
                fontWeight: FontWeight.bold,
                color: const Color(0xff845EC2),
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 12),
            _buildWelcomeBullet('Discover premium products tailored to your preferences'),
            _buildWelcomeBullet('Find customized dermatological skincare solutions'),
            _buildWelcomeBullet('Explore organic, satin velvet makeup collections'),
            _buildWelcomeBullet('Learn how the interactive boutique app layout works'),
            _buildWelcomeBullet('Complete instant orders easily through WhatsApp'),
            const SizedBox(height: 16),
            const Divider(color: Color(0xffFAF5FF), height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'USER ROLE: GUEST SHOPPER',
                  style: GoogleFonts.outfit(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade400,
                  ),
                ),
                Text(
                  'SKIN TYPE: DRY & SENSITIVE',
                  style: GoogleFonts.outfit(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xff845EC2),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4, left: 2, right: 8),
            child: Icon(Icons.circle, color: Color(0xff845EC2), size: 5),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xff4B5563),
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThinkingBubbles() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: const Color(0xff845EC2).withOpacity(0.1),
            child: const Icon(Icons.auto_awesome, color: Color(0xff845EC2), size: 10),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xff845EC2).withOpacity(0.08)),
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _currentStatusText,
                        style: GoogleFonts.outfit(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xff845EC2),
                        ),
                      ),
                      const SizedBox(width: 4),
                      SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          valueColor: AlwaysStoppedAnimation<Color>(const Color(0xff845EC2).withOpacity(0.5)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'ANALYZING BEAUTY PROFILE...',
                  style: GoogleFonts.outfit(
                    fontSize: 7.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageRow(SmetikMessage msg, bool isUser, List<Product> detectedProds) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            CircleAvatar(
              radius: 13,
              backgroundColor: const Color(0xff845EC2).withOpacity(0.08),
              child: const Icon(Icons.auto_awesome, color: Color(0xff845EC2), size: 11),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: isUser ? const Color(0xff845EC2) : Colors.white,
                    border: isUser ? null : Border.all(color: const Color(0xff845EC2).withOpacity(0.06)),
                    borderRadius: BorderRadius.only(
                      topLeft: isUser ? const Radius.circular(16) : Radius.zero,
                      topRight: isUser ? Radius.zero : const Radius.circular(16),
                      bottomLeft: const Radius.circular(16),
                      bottomRight: const Radius.circular(16),
                    ),
                    boxShadow: isUser
                        ? [
                            BoxShadow(
                              color: const Color(0xff845EC2).withOpacity(0.12),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            )
                          ]
                        : null,
                  ),
                  child: _parseFormattedContent(msg.content, isUser),
                ),
                const SizedBox(height: 4),
                // Timestamp
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isUser ? 'YOU • ' : 'SMETIK ASSISTANT • ',
                      style: GoogleFonts.outfit(
                        fontSize: 7.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade400,
                        letterSpacing: 0.2,
                      ),
                    ),
                    Text(
                      msg.timestamp,
                      style: GoogleFonts.outfit(
                        fontSize: 7.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),

                // Exquisite Product Recommendations!
                if (!isUser && detectedProds.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: 210,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xffFDFBFF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xff845EC2).withOpacity(0.1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '✨ RECOMMENDED FORMULATION',
                          style: GoogleFonts.outfit(
                            fontSize: 7.5,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xff845EC2),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Column(
                          children: detectedProds.map((p) => _buildCompactProductItem(p)).toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 13,
              backgroundColor: const Color(0xffFAF5FF),
              child: Text(
                'W',
                style: GoogleFonts.outfit(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff845EC2),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompactProductItem(Product p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xffF3E8FF).withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                image: NetworkImage(p.images.isNotEmpty ? p.images[0] : 'https://images.unsplash.com/photo-1556228720-195a672e8a03?w=100'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        p.category.toUpperCase(),
                        style: const TextStyle(fontSize: 7, color: Colors.grey, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${p.price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (match) => '${match[1]},')} TZS',
                      style: const TextStyle(fontSize: 8, color: Color(0xff845EC2), fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 9, color: Color(0xff1F2937), fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 3),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProductDetailsScreen(product: p),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: const Color(0xff845EC2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      '📦 View Product',
                      style: TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _parseFormattedContent(String text, bool isUser) {
    if (isUser) {
      return Text(
        text,
        style: GoogleFonts.outfit(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          height: 1.35,
        ),
      );
    }

    // Markdown simple bold/lists parser for beautiful rich model replies
    final lines = text.split('\n');
    final children = <Widget>[];

    for (var line in lines) {
      final trimmed = line.trim();
      if (trimmed == '---') {
        children.add(const Divider(color: Color(0xffF5F3FF), height: 12));
        continue;
      }

      if (trimmed.startsWith('### ')) {
        children.add(Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Text(
            '✨ ${trimmed.substring(4)}',
            style: GoogleFonts.outfit(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: const Color(0xff111827),
            ),
          ),
        ));
        continue;
      }

      if (trimmed.startsWith('* ') || trimmed.startsWith('- ')) {
        final content = trimmed.substring(2);
        children.add(Padding(
          padding: const EdgeInsets.only(left: 6, top: 2, bottom: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('• ', style: TextStyle(color: Color(0xff845EC2), fontSize: 11, fontWeight: FontWeight.bold)),
              Expanded(child: _parseInlineBold(content)),
            ],
          ),
        ));
        continue;
      }

      final numericMatch = RegExp(r'^(\d+)\.\s(.*)').firstMatch(trimmed);
      if (numericMatch != null) {
        final number = numericMatch.group(1);
        final content = numericMatch.group(2);
        children.add(Padding(
          padding: const EdgeInsets.only(left: 4, top: 2, bottom: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$number. ', style: const TextStyle(color: Color(0xff845EC2), fontSize: 11, fontWeight: FontWeight.bold)),
              Expanded(child: _parseInlineBold(content!)),
            ],
          ),
        ));
        continue;
      }

      if (trimmed.isEmpty) {
        children.add(const SizedBox(height: 4));
        continue;
      }

      children.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: _parseInlineBold(trimmed),
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  Widget _parseInlineBold(String content) {
    final parts = content.split('**');
    if (parts.length <= 1) {
      return Text(
        content,
        style: const TextStyle(fontSize: 11, color: Color(0xff374151), height: 1.45, fontWeight: FontWeight.w500),
      );
    }

    final spans = <TextSpan>[];
    for (int i = 0; i < parts.length; i++) {
      final isBold = i % 2 == 1;
      spans.add(TextSpan(
        text: parts[i],
        style: TextStyle(
          fontSize: 11,
          fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          color: isBold ? const Color(0xff845EC2) : const Color(0xff374151),
        ),
      ));
    }

    return RichText(
      text: TextSpan(
        children: spans,
        style: const TextStyle(height: 1.45),
      ),
    );
  }
}
