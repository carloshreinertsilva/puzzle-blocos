// Translations of the texts of one part of the game, keyed by the
// Portuguese original (see lib/l10n/idioma.dart): the shop, the wardrobe,
// the Passe do Capi, the Mercado do Capi and the test ads.

const Map<String, String> enLoja = {
  // --- Passe do Capi: track, countdown and premium perks ---
  'Trilha premium da temporada: itens exclusivos, mais estrelas e '
          'ferramentas, +1 dica grátis por partida e estrelas em dobro no '
          'Desafio diário.':
      "This season's premium track: exclusive items, more stars and tools, "
      '+1 free hint per game and double stars in the Daily Challenge.',
  'na hora, com o premium': 'at once, with premium',
  'nível {n} premium': 'level {n} premium',
  'nível {n} grátis': 'level {n} free',
  'Temporada {tema} · termina em {n} hora': '{tema} season · ends in {n} hour',
  'Temporada {tema} · termina em {n} horas':
      '{tema} season · ends in {n} hours',
  'Temporada {t} · termina em {n} hora': 'Season {t} · ends in {n} hour',
  'Temporada {t} · termina em {n} horas': 'Season {t} · ends in {n} hours',
  '{item}, {raridade}: {origem}': '{item}, {raridade}: {origem}',
  '{raridade} · já é seu': '{raridade} · already yours',
  'Ver {item} no Capi': 'See {item} on Capi',
  '+{n} dica grátis em cada partida': '+{n} free hint in every game',
  '+{n} dicas grátis em cada partida': '+{n} free hints in every game',
  'Estrelas em dobro no Desafio diário': 'Double stars in the Daily Challenge',
  'Premium ativo nesta temporada': 'Premium on this season',
  'Premium na temporada: {premios}.': 'Premium this season: {premios}.',
  'Comprando agora, você recebe na hora: {premios}.':
      'Buy now and get at once: {premios}.',
  '{n} ferramenta': '{n} tool',
  '{n} ferramentas': '{n} tools',
  '{n} item': '{n} item',
  '{n} itens': '{n} items',
  '{a} e {b}': '{a} and {b}',
  '{a}, {b} e {c}': '{a}, {b} and {c}',
  // --- Inviting friends ---
  "Presente de quem entra pelo convite de um amigo":
      "A gift for whoever joins through a friend's invite",
  "Convide {n} amigo para jogar": "Invite {n} friend to play",
  "Convide {n} amigos para jogar": "Invite {n} friends to play",
  "Vem jogar CapiBlocks comigo! Encaixe blocos, salve filhotes e construa a Vila do Capi. Entrando pelo meu convite você ganha {estrelas} estrelas e um presente: {link} (código {codigo})": "Come play CapiBlocks with me! Fit blocks, rescue pups and build Capi's Village. Join with my invite and get {estrelas} stars and a gift: {link} (code {codigo})",
  "Amigos no CapiBlocks! Você ganhou: {premio}":
      "Friends in CapiBlocks! You got: {premio}",
  "Capi Embaixador! Continue chamando amigos":
      "Capi Ambassador! Keep inviting friends",
  "Convide amigos e ganhe: {premio}": "Invite friends and get: {premio}",
  "Convidar amigos": "Invite friends",
  "Vem jogar CapiBlocks comigo!": "Come play CapiBlocks with me!",
  "Convite copiado! Cole no WhatsApp.": "Invite copied! Paste it in WhatsApp.",
  "O código tem 6 letras e números. Confira e tente de novo.":
      "The code has 6 letters and numbers. Check it and try again.",
  "Esse é o seu código: mande para um amigo!":
      "That's your own code: send it to a friend!",
  "Presente do convite: {n} estrelas e {item}!":
      "Invite gift: {n} stars and {item}!",
  "Convide amigos": "Invite friends",
  "Capi Embaixador": "Capi Ambassador",
  "Chame amigos para a Vila do Capi! Quem entra pelo seu convite ganha {n} estrelas e o {item}. Cada amigo que chegar à fase {fase} conta para os seus prêmios.": "Bring friends to Capi's Village! Whoever joins with your invite gets {n} stars and the {item}. Each friend who reaches level {fase} counts toward your rewards.",
  "{n} amigo já chegou à fase {fase}": "{n} friend has reached level {fase}",
  "{n} amigos já chegaram à fase {fase}":
      "{n} friends have reached level {fase}",
  "Os convites contam no app do celular.": "Invites count in the phone app.",
  "Seu código: {codigo}": "Your code: {codigo}",
  "Convidar pelo WhatsApp": "Invite via WhatsApp",
  "Compartilhar convite": "Share invite",
  "Ganhou um convite? Digite o código:": "Got an invite? Type the code:",
  "Código do convite": "Invite code",
  "Usar": "Use",
  "Usar código do convite": "Use invite code",
  "{n} amigo: {premio}": "{n} friend: {premio}",
  "{n} amigos: {premio}": "{n} friends: {premio}",
  "{meta}, ganho": "{meta}, earned",
  "{n} amigo": "{n} friend",
  "{n} amigos": "{n} friends",
  "Presente seu!": "It's yours!",
  "Você foi convidado!": "You've been invited!",
  "{n} estrelas e o {item} já estão com você. Bom jogo!":
      "{n} stars and the {item} are yours. Have fun!",
  "Um amigo te chamou para a Vila do Capi. Seu presente: {n} estrelas e o {item}.": "A friend invited you to Capi's Village. Your gift: {n} stars and the {item}.",
  "Pegar presente": "Get gift",
  "Laço da Amizade": "Friendship Bow",
  "Presente para quem chega pelo convite de um amigo.":
      "A gift for whoever arrives through a friend's invite.",
  "Faixa de Embaixador": "Ambassador Sash",
  "Para o Capi Embaixador, que trouxe 3 amigos.":
      "For the Capi Ambassador, who brought 3 friends.",
  "Coroa de Amizade": "Friendship Crown",
  "Corações dourados: 5 amigos na Vila do Capi.":
      "Golden hearts: 5 friends in Capi's Village.",
  "Convide 5 amigos para jogar": "Invite 5 friends to play",
  // Invite card on the menu (core/cartao_convite.dart).
  "Convide e ganhe prêmios": "Invite and win prizes",
  'Convide e ganhe {n} ★': 'Invite and get {n} ★',
  'Convide e ganhe {n} ★ (uma vez por dia)':
      'Invite and get {n} ★ (once a day)',
  'Estrelas do convite de hoje já ganhas. Amanhã tem mais!':
      "Today's invite stars are yours. More tomorrow!",
  '+{n} ★ pelo convite!': '+{n} ★ for the invite!',
  "Um presente para o seu amigo": "A gift for your friend",
  "Ajude a vila do Capi a crescer": "Help Capi's village grow",
  "Ganhe {primeiro} já com o primeiro amigo e a {ultimo} com {n}. Conta quem chegar à fase {fase}.": "Get {primeiro} with your first friend and the {ultimo} with {n}. Friends count once they reach level {fase}.",
  "Quem entra pelo seu convite ganha {n} estrelas e o {item}.":
      "Whoever joins with your invite gets {n} stars and the {item}.",
  "Chame um amigo para jogar. Quanto mais gente, mais animada fica a vila!":
      "Invite a friend to play. The more people, the livelier the village!",
  "Convidar": "Invite",
  "Seus amigos ganham 50 estrelas!": "Your friends get 50 stars!",
  "Chame um amigo para a Vila!": "Bring a friend to the Village!",
  // --- Summer season (January) ---
  "Verão": "Summer",
  "Chapéu de Melancia": "Watermelon Hat",
  "Refrescante: vem na hora com o Passe de Verão.":
      "Refreshing: comes right away with the Summer Pass.",
  "Vem com o premium do Passe de Verão": "Comes with the Summer Pass premium",
  "Máscara de Mergulho": "Diving Mask",
  "Com snorkel, para mergulhar nos combos.":
      "With a snorkel, to dive into combos.",
  "Prancha de Surfe": "Surfboard",
  "Pegando a onda das linhas limpas.": "Riding the wave of cleared lines.",
  "Colar de Conchas": "Shell Necklace",
  "Achadinhos da praia, com uma estrela-do-mar.":
      "Beach finds, with a starfish.",
  // --- Seasons of the Passe do Capi (Christmas) ---
  "Vem com o premium do Passe deste mês":
      "Comes with this month's premium Pass",
  "Trilha do Passe do Capi deste mês": "On this month's Capi Pass track",
  "Volta no Passe de {mes}": "Comes back in the {mes} Pass",
  "Trilha premium liberada! {item} já está no Capi.":
      "Premium track unlocked! Capi is already wearing {item}.",
  "Temporada {tema} · termina em {n} dia": "{tema} season · ends in {n} day",
  "Temporada {tema} · termina em {n} dias": "{tema} season · ends in {n} days",
  "Ganhe na hora: {item}, {raridade}": "Get it right away: {item}, {raridade}",
  "Ganhe na hora": "Get it right away",
  "Só neste mês. Depois, é seu para sempre.":
      "This month only. Then it's yours forever.",
  "Premium: os itens da temporada, mais estrelas e ferramentas. Você vê tudo antes de comprar.": "Premium: the season's items, plus stars and tools. You see everything before you buy.",
  "Natal": "Christmas",
  "Gorro de Papai Noel": "Santa Hat",
  "Ho-ho-ho! Vem na hora com o Passe de Natal.":
      "Ho-ho-ho! Comes right away with the Christmas Pass.",
  "Chifres de Rena": "Reindeer Antlers",
  "Para puxar o trenó dos blocos.": "For pulling the block sleigh.",
  "Cachecol Natalino": "Christmas Scarf",
  "Listrado de vermelho e verde, quentinho.":
      "Red and green stripes, nice and warm.",
  "Sininho de Natal": "Christmas Bell",
  "Plim-plim a cada linha limpa.": "Ding-ding with every line cleared.",
  "Vem com o premium do Passe de Natal":
      "Comes with the Christmas Pass premium",
  "Trilha premium do Passe de Natal": "Christmas Pass premium track",
  "Do Passe do Capi de novembro.": "From November's Capi Pass.",
  "janeiro": "January",
  "fevereiro": "February",
  "março": "March",
  "abril": "April",
  "maio": "May",
  "junho": "June",
  "julho": "July",
  "agosto": "August",
  "setembro": "September",
  "outubro": "October",
  "novembro": "November",
  "dezembro": "December",
  // --- Wardrobe screen and Today's deals ---
  "{item} é seu! Já está no Capi.": "{item} is yours! Capi is wearing it.",
  "Ofertas do dia": "Today's deals",
  "mudam em {h} h {min} min": "change in {h} h {min} min",
  "Aparece nas Ofertas do dia, na Loja":
      "Shows up in Today's deals, in the Shop",
  "{n} prêmio pronto": "{n} reward ready",
  "{n} prêmios prontos": "{n} rewards ready",
  "Nível {n}": "Level {n}",
  "Vestir": "Wear",
  "Vestir {item}": "Wear {item}",
  "Vestindo agora": "Wearing it now",
  "Oferta do dia: {n} estrelas. Faltam {falta}.":
      "Today's deal: {n} stars. {falta} to go.",
  "Oferta do dia: {n}": "Today's deal: {n}",
  "Oferta do dia: {preco}": "Today's deal: {preco}",
  "{tipo}: {tem} de {total}": "{tipo}: {tem} of {total}",
  "Vestindo": "Wearing",
  "Oferta": "Deal",
  "Olha as ofertas do dia!": "Check out today's deals!",
  "Prêmios da temporada": "Season rewards",
  // --- Wardrobe: slots, rarities and collections (data in wardrobe.dart) ---
  'Cabeça': 'Head',
  'Rosto': 'Face',
  'Pescoço': 'Neck',
  'Costas': 'Back',
  'Pelagem': 'Fur',
  'Comum': 'Common',
  'Raro': 'Rare',
  'Épico': 'Epic',
  'Lendário': 'Legendary',
  'Inverno': 'Winter',
  'Praia': 'Beach',
  'Arraiá': 'Hoedown',
  'Gala': 'Gala',
  'Aventura': 'Adventure',

  // --- Items (wardrobe.dart and hats.dart) ---
  'Capacete de Obra': 'Hard Hat',
  'O clássico capacete amarelo do Capi construtor.':
      "Builder Capi's classic yellow hard hat.",
  'Chapéu de Palha': 'Straw Hat',
  'Fresco e aconchegante para um dia na praia.':
      'Cool and cozy for a beach day.',
  'Fresco e aconchegante para um dia tranquilo na vila.':
      'Cool and cozy for a quiet day in the village.',
  'Chapéu de Festa': 'Party Hat',
  'Colorido, com confetes e pompom.': 'Colorful, with confetti and a pompom.',
  'Colorido com confetes e pompom festivo!':
      'Colorful, with confetti and a party pompom!',
  'Touca de Inverno': 'Winter Beanie',
  'Quentinha, com pompom.': 'Warm and snug, with a pompom.',
  'Chapéu de Chef': "Chef's Hat",
  'Para quem cozinha as melhores combinações.':
      'For whoever cooks up the best combos.',
  'Para quem cozinha as melhores combinações no tabuleiro.':
      'For whoever cooks up the best combos on the board.',
  'Tricórnio Pirata': 'Pirate Tricorn',
  'À caça de estrelas e tesouros pela ilha.':
      'Hunting stars and treasure across the island.',
  'Ahoy! À caça de estrelas e tesouros pela ilha.':
      'Ahoy! Hunting stars and treasure across the island.',
  'Chapéu Caipira': 'Country Hat',
  'Palha com remendo e fita xadrez: é arraiá!':
      'Patched straw and a plaid ribbon: party time!',
  'Palha com remendo e fita xadrez.': 'Patched straw with a plaid ribbon.',
  'Chapéu de Mago': 'Wizard Hat',
  'Místico e estrelado.': 'Mystic and starry.',
  'Místico e estrelado para quem faz mágicas no tabuleiro.':
      'Mystic and starry, for those who work magic on the board.',
  'Coroa Real': 'Royal Crown',
  'Dourada e nobre, digna de um rei dos blocos.':
      'Golden and noble, fit for a king of blocks.',
  'Cartola VIP': 'VIP Top Hat',
  'Elegância de quem joga sem interrupções.':
      'Style for those who play without interruptions.',
  'Vem com Remover anúncios': 'Comes with Remove ads',
  'Capacete Fundador': "Founder's Helmet",
  'Dourado, com estrela: para quem chegou primeiro.':
      'Golden, with a star: for the very first players.',
  'Dourado, com estrela: para quem chegou primeiro à vila.':
      'Golden, with a star: for the first to reach the village.',
  'Vem com o Pacote Inicial': 'Comes with the Starter Pack',
  'Coroa de Estrelas': 'Star Crown',
  'Brilha como o céu da vila à noite.': 'Shines like the village sky at night.',
  'Óculos de Sol': 'Sunglasses',
  'Estilo de praia.': 'Beach style.',
  'Bigodão': 'Big Mustache',
  'Bigode de quadrilha, bem enrolado.': 'A curly square-dance mustache.',
  'Óculos de Coração': 'Heart Glasses',
  'Para quem ama montar blocos.': 'For those who love stacking blocks.',
  'Monóculo': 'Monocle',
  'Muito chique, com correntinha dourada.':
      'Very fancy, with a little gold chain.',
  'Máscara de Herói': 'Hero Mask',
  'O protetor secreto da vila.': "The village's secret protector.",
  'Cachecol Listrado': 'Striped Scarf',
  'Vermelho e branco, para os dias frios.': 'Red and white, for chilly days.',
  'Gravata-Borboleta': 'Bow Tie',
  'Pronto para a festa de gala.': 'Ready for the gala.',
  'Lenço Xadrez': 'Plaid Bandana',
  'O lenço da quadrilha.': 'The square-dance bandana.',
  'Colar de Flores': 'Flower Lei',
  'Aloha! Direto da praia.': 'Aloha! Straight from the beach.',
  'Mochila de Trilha': 'Hiking Backpack',
  'Cabe um lanche e muitos blocos.': 'Fits a snack and lots of blocks.',
  'Boia de Patinho': 'Duckie Float',
  'Para nadar no lago da vila.': 'For swimming in the village pond.',
  'Capa Real': 'Royal Cape',
  'Vermelha, com gola de arminho.': 'Red, with an ermine collar.',
  'Asinhas de Anjo': 'Angel Wings',
  'Batem de leve quando o Capi fica feliz.': 'They flutter when Capi is happy.',
  'Caramelo': 'Caramel',
  'A cor de sempre do Capi.': "Capi's classic color.",
  'Chocolate': 'Chocolate',
  'Pelo marrom escuro e macio.': 'Soft, dark brown fur.',
  'Neve': 'Snow',
  'Branquinho como a neve.': 'White as snow.',
  'Dourado': 'Golden',
  'Brilha ao sol.': 'Shines in the sun.',
  'Arco-Íris': 'Rainbow',
  'Todas as cores dos blocos.': 'Every color of the blocks.',
  'Galáxia': 'Galaxy',
  'Pelo azul-noite, cheio de estrelinhas.':
      'Midnight-blue fur full of tiny stars.',
  'Óculos Estrelados': 'Starry Glasses',
  'Do Passe do Capi, temporada 1.': 'From the Capi Pass, season 1.',
  'Medalha da Temporada': 'Season Medal',
  'Colar de Diamante': 'Diamond Necklace',
  'Brilha a cada combo.': 'Sparkles with every combo.',
  'Mochila a Jato': 'Jetpack',
  'Para chegar mais rápido à próxima fase.': 'To reach the next level faster.',

  // --- How to get an item ---
  'Grátis': 'Free',
  '{n} estrelas': '{n} stars',
  '{n} estrela': '{n} star',
  'Complete a coleção {colecao}': 'Complete the {colecao} collection',
  'Trilha premium do Passe do Capi': 'Capi Pass premium track',
  'Aparece à venda no Mercado do Capi': "Shows up for sale in Capi's Market",

  // --- Wardrobe dialog ---
  '{item} é seu!': '{item} is yours!',
  'Coleção completa! Você ganhou: {itens}.':
      'Collection complete! You got: {itens}.',
  'Capi com a roupa escolhida. Toque para trocar o humor':
      'Capi in the chosen outfit. Tap to change the mood',
  'Guarda-Roupa': 'Wardrobe',
  'Guarda-Roupa do Capi': "Capi's Wardrobe",
  'Fechar': 'Close',
  'Toque num item para provar no Capi.': 'Tap an item to try it on Capi.',
  'Equipar': 'Wear',
  'Equipar {item}': 'Wear {item}',
  'Tirar': 'Take off',
  'Tirar {item}': 'Take off {item}',
  'Em uso': 'Wearing',
  'Comprar por {preco}': 'Buy for {preco}',
  'Comprar {item} por {preco} estrelas': 'Buy {item} for {preco} stars',
  'Faltam {n} estrelas para comprar.': '{n} more stars to buy it.',
  'Mercado': 'Market',
  'Coleções': 'Collections',
  'Aba {aba}': '{aba} tab',
  'Vídeo {feitos} de {total} para {item}.':
      'Video {feitos} of {total} for {item}.',
  'Ou com vídeos: {feitos} de {total}. Volte amanhã para assistir mais.':
      'Or with videos: {feitos} of {total}. Come back tomorrow for more.',
  'Ou ganhe com vídeos: {feitos}/{total}':
      'Or earn it with videos: '
      '{feitos}/{total}',
  'Ver vídeo para ganhar {item}: {feitos} de {total}':
      'Watch a video to earn {item}: {feitos} of {total}',
  'Pagamento pendente: o item chega quando ele for aprovado.':
      'Payment pending: the item arrives once it is approved.',
  'Não deu para comprar agora. Tente de novo mais tarde.':
      "Couldn't buy it right now. Try again later.",
  'Ofertas de hoje · mudam em {h} h {min} min':
      "Today's deals · change in {h} h {min} min",
  'O pagamento é feito pela App Store. Nada aqui é sorteio: você sempre sabe o que está comprando.': 'Payment is handled by the App Store. Nothing here is random: you always know what you are buying.',
  'A loja não respondeu agora. Tente de novo daqui a pouco.':
      "The shop didn't answer right now. Try again in a moment.",
  'Loja sem resposta agora': 'Shop not answering right now',
  'Conectando à loja...': 'Connecting to the shop...',
  'A App Store não respondeu agora. Confira a internet e tente de novo.': "The App Store didn't answer right now. Check your internet and try again.",
  'O Google Play não respondeu agora. Confira a internet e tente de novo.':
      "Google Play didn't answer right now. Check your internet and try again.",
  'À venda no app Android': 'For sale in the Android app',
  'de {preco}': 'was {preco}',
  'Todo dia tem ofertas novas, na mesma ordem para todos: '
          'nada é sorteado.':
      'New deals every day, in the same order for everyone: '
      'nothing is random.',
  'Seu': 'Yours',
  'Comprar {item} por {preco}': 'Buy {item} for {preco}',
  'Junte todos os itens de uma coleção e ganhe o prêmio dela.':
      'Collect every item in a collection to win its prize.',
  'Coleção {nome}: {tem} de {total}. Prêmio: {premio}, ganho':
      '{nome} collection: {tem} of {total}. Prize: {premio}, won',
  'Coleção {nome}: {tem} de {total}. Prêmio: {premio}':
      '{nome} collection: {tem} of {total}. Prize: {premio}',
  'Prêmio: {premio} ({raridade})': 'Prize: {premio} ({raridade})',
  'em uso': 'wearing',
  'seu': 'yours',
  'bloqueado': 'locked',
  'EM USO': 'WEARING',

  // --- Passe do Capi ---
  '{n} martelo': '{n} hammer',
  '{n} martelos': '{n} hammers',
  '{n} pá': '{n} shovel',
  '{n} pás': '{n} shovels',
  '{n} troca de peças': '{n} piece swap',
  '{n} trocas de peças': '{n} piece swaps',
  '{n} giro': '{n} spin',
  '{n} giros': '{n} spins',
  'Você ganhou: {premio}!': 'You got: {premio}!',
  'Trilha premium liberada! Pegue seus prêmios.':
      'Premium track unlocked! Grab your prizes.',
  'Pagamento pendente: a trilha libera quando ele for aprovado.':
      'Payment pending: the track unlocks once it is approved.',
  'Passe do Capi': 'Capi Pass',
  'Temporada {t} · termina em {n} dia': 'Season {t} · ends in {n} day',
  'Temporada {t} · termina em {n} dias': 'Season {t} · ends in {n} days',
  'Nível {n} de {total}': 'Level {n} of {total}',
  'Passe completo nesta temporada!': 'Pass complete this season!',
  'Cada estrela ganha jogando vale 1 ponto: '
          '{feitos}/{total} para o próximo nível.':
      'Every star earned by playing is worth 1 point: '
      '{feitos}/{total} to the next level.',
  'Premium': 'Premium',
  'A trilha premium sai no app Android (Google Play).':
      'The premium track is in the Android app (Google Play).',
  'Premium: 1 lendário exclusivo, 2 raros exclusivos, 140 estrelas e '
          'ferramentas. Você vê tudo antes de comprar.':
      'Premium: 1 exclusive legendary, 2 exclusive rares, 140 stars and '
      'tools. You see everything before you buy.',
  'Abrindo…': 'Opening…',
  'Premium · {preco} (lançamento)': 'Premium · {preco} (launch)',
  'Liberar premium · {preco}': 'Unlock premium · {preco}',
  'Liberar a trilha premium do Passe por {preco}':
      'Unlock the Pass premium track for {preco}',
  'já pego': 'claimed',
  'pegar': 'claim',
  'nível {n}': 'level {n}',
  'Nível {n} premium: {premio}, {estado}':
      'Level {n} premium: {premio}, '
      '{estado}',
  'Nível {n} grátis: {premio}, {estado}': 'Level {n} free: {premio}, {estado}',

  // --- Shop ---
  'Remover anúncios': 'Remove ads',
  'Sem anúncios entre fases, para sempre. De presente: a Cartola VIP.':
      'No ads between levels, forever. Bonus gift: the VIP Top Hat.',
  'Pacote Inicial': 'Starter Pack',
  'Sem anúncios + 500 estrelas + Capacete Fundador + Cartola VIP + kit de ferramentas.':
      "No ads + 500 stars + Founder's Helmet + VIP Top Hat + tool kit.",
  'Presente para os Fundadores!': 'A gift for our Founders!',
  'O Pacote Inicial ficou maior, e quem já tinha comprado ganha a diferença: +{n} estrelas, a Cartola VIP e um kit de ferramentas. Obrigado por apoiar o CapiBlocks!': 'The Starter Pack got bigger, and everyone who already bought it gets the difference: +{n} stars, the VIP Top Hat and a tool kit. Thanks for supporting CapiBlocks!',
  '150 estrelas': '150 stars',
  '400 estrelas': '400 stars',
  '1.000 estrelas': '1,000 stars',
  'Kit de ferramentas': 'Tool kit',
  '3 martelos, 3 pás e 3 trocas de peças.':
      '3 hammers, 3 shovels and 3 piece swaps.',
  'Passe do Capi premium': 'Capi Pass Premium',
  'Item lendário do Capi.': 'A legendary Capi item.',
  'Pelagem Arco-Íris': 'Rainbow Fur',
  'Pelagem Galáxia': 'Galaxy Fur',
  'Pronto! {produto} é seu.': 'Done! {produto} is yours.',
  'Pagamento pendente. Assim que for aprovado, entregamos na hora.':
      "Payment pending. As soon as it's approved, it's yours.",
  'Não deu certo agora. Tente de novo.': "That didn't work. Try again.",
  'A loja não está disponível agora. Tente mais tarde.':
      "The shop isn't available right now. Try again later.",
  'Pronto! Suas compras foram verificadas.':
      'Done! Your purchases have been checked.',
  'Loja do Capi': "Capi's Shop",
  'Você tem {n} estrelas': 'You have {n} stars',
  'Sem anúncios entre fases': 'No ads between levels',
  'Obrigado por apoiar o CapiBlocks!': 'Thanks for supporting CapiBlocks!',
  'Abrir o Passe do Capi': 'Open the Capi Pass',
  'Premium liberado nesta temporada. Toque para ver.':
      'Premium unlocked this season. Tap to see.',
  'Trilha premium da temporada: {preco}. Toque para ver.':
      "This season's premium track: {preco}. Tap to see.",
  'Abrir o Mercado do Capi': "Open Capi's Market",
  'Mercado do Capi': "Capi's Market",
  'Hoje: {item} (lendário). Ofertas novas todo dia.':
      'Today: {item} (legendary). New deals every day.',
  'Estrelas': 'Stars',
  'Restaurar compras': 'Restore purchases',
  'Verificando…': 'Checking…',
  'Recupere o que você já comprou': "Get back what you've already bought",
  'Nenhuma compra para restaurar nesta conta. Estrelas, Kit, Cofrinho '
          'e Passe são usados na hora e não voltam.':
      'No purchases to restore on this account. Stars, the Tool kit, the '
      'Piggy Bank and the Pass are used right away and do not come back.',
  'Pronto! {n} compra restaurada.': 'Done! {n} purchase restored.',
  'Pronto! {n} compras restauradas.': 'Done! {n} purchases restored.',
  'O pagamento é feito pelo Google Play. Nada aqui é sorteio: '
          'você sempre sabe o que está comprando.':
      'Payment is handled by Google Play. Nothing here is random: '
      'you always know what you are buying.',
  'Oferta de boas-vindas: acaba em {n} dias': 'Welcome offer: ends in {n} days',
  'Oferta de boas-vindas: acaba em {n} h': 'Welcome offer: ends in {n} h',

  // --- Piggy bank and offers ---
  'Cofrinho do Capi': "Capi's Piggy Bank",
  'Quebre o cofrinho e leve todas as estrelas guardadas.':
      'Break the piggy bank and take every star inside.',
  'Cheio! Quebre para levar tudo.': 'Full! Break it to take everything.',
  'Cada estrela que você ganha jogando, o Capi guarda outra aqui.':
      'For every star you earn playing, Capi saves another one here.',
  '{n} de {max} estrelas guardadas': '{n} of {max} stars saved',
  'Quebrar o cofrinho por {preco}': 'Break the piggy bank for {preco}',
  'Quebrar: {n} ★ por {preco}': 'Break: {n} ★ for {preco}',
  'Junte {n} para quebrar': 'Save {n} to break it',
  'Oferta de boas-vindas': 'Welcome offer',
  '100 estrelas + 1 martelo, 1 pá e 1 troca de peças. Só uma vez.':
      '100 stars + 1 hammer, 1 shovel and 1 piece swap. Just once.',
  'Um presente de boas-vindas!': 'A welcome gift!',
  '{n} estrelas + 1 martelo, 1 pá e 1 troca de peças por só {preco}. Oferta única, por 48 horas.': '{n} stars + 1 hammer, 1 shovel and 1 piece swap for just {preco}. One-time offer, for 48 hours.',
  'Ver oferta': 'See offer',
  'Ou complete agora: {n} ★ por {preco}':
      'Or complete it now: {n} ★ for {preco}',
  'Oba! Agora dá para construir.': 'Yay! Now you can build it.',

  // --- Ads (test placeholders and messages) ---
  'Anúncio com recompensa (teste)': 'Rewarded ad (test)',
  'Anúncio entre fases (teste)': 'Between-levels ad (test)',
  'Nenhum vídeo disponível agora. Tente de novo daqui a pouco.':
      'No video available right now. Try again in a bit.',
  'Carregando vídeo': 'Loading video',
  // --- Shop: what App Review needs to find each purchase ---
  'Não deu para verificar suas compras agora. Tente de novo.':
      "Couldn't check your purchases right now. Try again.",
  'Oferta por tempo limitado: acaba em {n} dias':
      'Limited-time offer: ends in {n} days',
  'Oferta por tempo limitado: acaba em {n} h':
      'Limited-time offer: ends in {n} h',
  '{produto}: já é seu': '{produto}: already yours',
  'Veio no Pacote Inicial: sem anúncios entre fases. '
          'Obrigado por apoiar o CapiBlocks!':
      'Included in the Starter Pack: no ads between levels. '
      'Thanks for supporting CapiBlocks!',
  'Sem anúncios entre fases. Obrigado por apoiar o CapiBlocks!':
      'No ads between levels. Thanks for supporting CapiBlocks!',
  'Falta {n} estrela para poder quebrar (mínimo {min}).':
      '{n} more star needed to break it (minimum {min}).',
  'Faltam {n} estrelas para poder quebrar (mínimo {min}).':
      '{n} more stars needed to break it (minimum {min}).',
  'Cofrinho do Capi, {preco}: falta {n} estrela para quebrar':
      "Capi's Piggy Bank, {preco}: {n} more star needed to break it",
  'Cofrinho do Capi, {preco}: faltam {n} estrelas para quebrar':
      "Capi's Piggy Bank, {preco}: {n} more stars needed to break it",
  'Quebrar por {preco} com {n} ★': 'Break for {preco} at {n} ★',
  'Nada aqui é sorteio: você sempre sabe o que está comprando.':
      'Nothing here is random: you always know what you are buying.',
  'A loja não respondeu agora. Toque no botão para tentar de novo.':
      "The shop didn't answer right now. Tap the button to try again.",
};

const Map<String, String> esLoja = {
  // --- Passe do Capi: track, countdown and premium perks ---
  'Trilha premium da temporada: itens exclusivos, mais estrelas e '
          'ferramentas, +1 dica grátis por partida e estrelas em dobro no '
          'Desafio diário.':
      'Ruta premium de la temporada: objetos exclusivos, más estrellas y '
      'herramientas, +1 pista gratis por partida y estrellas dobles en el '
      'Desafío diario.',
  'na hora, com o premium': 'al instante, con el premium',
  'nível {n} premium': 'nivel {n} premium',
  'nível {n} grátis': 'nivel {n} gratis',
  'Temporada {tema} · termina em {n} hora':
      'Temporada {tema} · termina en {n} hora',
  'Temporada {tema} · termina em {n} horas':
      'Temporada {tema} · termina en {n} horas',
  'Temporada {t} · termina em {n} hora': 'Temporada {t} · termina en {n} hora',
  'Temporada {t} · termina em {n} horas':
      'Temporada {t} · termina en {n} horas',
  '{item}, {raridade}: {origem}': '{item}, {raridade}: {origem}',
  '{raridade} · já é seu': '{raridade} · ya es tuyo',
  'Ver {item} no Capi': 'Ver {item} en Capi',
  '+{n} dica grátis em cada partida': '+{n} pista gratis en cada partida',
  '+{n} dicas grátis em cada partida': '+{n} pistas gratis en cada partida',
  'Estrelas em dobro no Desafio diário':
      'Estrellas dobles en el Desafío diario',
  'Premium ativo nesta temporada': 'Premium activo esta temporada',
  'Premium na temporada: {premios}.': 'Premium en la temporada: {premios}.',
  'Comprando agora, você recebe na hora: {premios}.':
      'Si compras ahora, recibes al instante: {premios}.',
  '{n} ferramenta': '{n} herramienta',
  '{n} ferramentas': '{n} herramientas',
  '{n} item': '{n} objeto',
  '{n} itens': '{n} objetos',
  '{a} e {b}': '{a} y {b}',
  '{a}, {b} e {c}': '{a}, {b} y {c}',
  // --- Inviting friends ---
  "Presente de quem entra pelo convite de um amigo":
      "Regalo para quien entra con la invitación de un amigo",
  "Convide {n} amigo para jogar": "Invita a {n} amigo a jugar",
  "Convide {n} amigos para jogar": "Invita a {n} amigos a jugar",
  "Vem jogar CapiBlocks comigo! Encaixe blocos, salve filhotes e construa a Vila do Capi. Entrando pelo meu convite você ganha {estrelas} estrelas e um presente: {link} (código {codigo})": "¡Ven a jugar CapiBlocks conmigo! Encaja bloques, salva cachorritos y construye la Villa de Capi. Entrando con mi invitación ganas {estrelas} estrellas y un regalo: {link} (código {codigo})",
  "Amigos no CapiBlocks! Você ganhou: {premio}":
      "¡Amigos en CapiBlocks! Ganaste: {premio}",
  "Capi Embaixador! Continue chamando amigos":
      "¡Embajador Capi! Sigue invitando amigos",
  "Convide amigos e ganhe: {premio}": "Invita amigos y gana: {premio}",
  "Convidar amigos": "Invitar amigos",
  "Vem jogar CapiBlocks comigo!": "¡Ven a jugar CapiBlocks conmigo!",
  "Convite copiado! Cole no WhatsApp.":
      "¡Invitación copiada! Pégala en WhatsApp.",
  "O código tem 6 letras e números. Confira e tente de novo.":
      "El código tiene 6 letras y números. Revísalo e inténtalo de nuevo.",
  "Esse é o seu código: mande para um amigo!":
      "Ese es tu código: ¡envíaselo a un amigo!",
  "Presente do convite: {n} estrelas e {item}!":
      "Regalo de invitación: ¡{n} estrellas y {item}!",
  "Convide amigos": "Invita amigos",
  "Capi Embaixador": "Embajador Capi",
  "Chame amigos para a Vila do Capi! Quem entra pelo seu convite ganha {n} estrelas e o {item}. Cada amigo que chegar à fase {fase} conta para os seus prêmios.": "¡Trae amigos a la Villa de Capi! Quien entra con tu invitación gana {n} estrellas y el {item}. Cada amigo que llegue al nivel {fase} cuenta para tus premios.",
  "{n} amigo já chegou à fase {fase}": "{n} amigo ya llegó al nivel {fase}",
  "{n} amigos já chegaram à fase {fase}":
      "{n} amigos ya llegaron al nivel {fase}",
  "Os convites contam no app do celular.":
      "Las invitaciones cuentan en la app del celular.",
  "Seu código: {codigo}": "Tu código: {codigo}",
  "Convidar pelo WhatsApp": "Invitar por WhatsApp",
  "Compartilhar convite": "Compartir invitación",
  "Ganhou um convite? Digite o código:": "¿Te invitaron? Escribe el código:",
  "Código do convite": "Código de invitación",
  "Usar": "Usar",
  "Usar código do convite": "Usar código de invitación",
  "{n} amigo: {premio}": "{n} amigo: {premio}",
  "{n} amigos: {premio}": "{n} amigos: {premio}",
  "{meta}, ganho": "{meta}, ganado",
  "{n} amigo": "{n} amigo",
  "{n} amigos": "{n} amigos",
  "Presente seu!": "¡Es tuyo!",
  "Você foi convidado!": "¡Te invitaron!",
  "{n} estrelas e o {item} já estão com você. Bom jogo!":
      "{n} estrellas y el {item} ya son tuyos. ¡Buen juego!",
  "Um amigo te chamou para a Vila do Capi. Seu presente: {n} estrelas e o {item}.": "Un amigo te invitó a la Villa de Capi. Tu regalo: {n} estrellas y el {item}.",
  "Pegar presente": "Recibir regalo",
  "Laço da Amizade": "Lazo de la Amistad",
  "Presente para quem chega pelo convite de um amigo.":
      "Regalo para quien llega con la invitación de un amigo.",
  "Faixa de Embaixador": "Banda de Embajador",
  "Para o Capi Embaixador, que trouxe 3 amigos.":
      "Para el Embajador Capi, que trajo 3 amigos.",
  "Coroa de Amizade": "Corona de la Amistad",
  "Corações dourados: 5 amigos na Vila do Capi.":
      "Corazones dorados: 5 amigos en la Villa de Capi.",
  "Convide 5 amigos para jogar": "Invita a 5 amigos a jugar",
  // Invite card on the menu (core/cartao_convite.dart).
  "Convide e ganhe prêmios": "Invita y gana premios",
  'Convide e ganhe {n} ★': 'Invita y gana {n} ★',
  'Convide e ganhe {n} ★ (uma vez por dia)':
      'Invita y gana {n} ★ (una vez al día)',
  'Estrelas do convite de hoje já ganhas. Amanhã tem mais!':
      'Ya ganaste las estrellas de la invitación de hoy. ¡Mañana hay más!',
  '+{n} ★ pelo convite!': '¡+{n} ★ por la invitación!',
  "Um presente para o seu amigo": "Un regalo para tu amigo",
  "Ajude a vila do Capi a crescer": "Ayuda a crecer la villa de Capi",
  "Ganhe {primeiro} já com o primeiro amigo e a {ultimo} com {n}. Conta quem chegar à fase {fase}.": "Gana {primeiro} con tu primer amigo y la {ultimo} con {n}. Cuenta quien llegue al nivel {fase}.",
  "Quem entra pelo seu convite ganha {n} estrelas e o {item}.":
      "Quien entra con tu invitación gana {n} estrellas y el {item}.",
  "Chame um amigo para jogar. Quanto mais gente, mais animada fica a vila!":
      "Invita a un amigo a jugar. ¡Cuanta más gente, más animada la villa!",
  "Convidar": "Invitar",
  "Seus amigos ganham 50 estrelas!": "¡Tus amigos ganan 50 estrellas!",
  "Chame um amigo para a Vila!": "¡Trae un amigo a la Villa!",
  // --- Summer season (January) ---
  "Verão": "Verano",
  "Chapéu de Melancia": "Sombrero de Sandía",
  "Refrescante: vem na hora com o Passe de Verão.":
      "Refrescante: llega al instante con el Pase de Verano.",
  "Vem com o premium do Passe de Verão":
      "Viene con el premium del Pase de Verano",
  "Máscara de Mergulho": "Máscara de Buceo",
  "Com snorkel, para mergulhar nos combos.":
      "Con snorkel, para sumergirse en los combos.",
  "Prancha de Surfe": "Tabla de Surf",
  "Pegando a onda das linhas limpas.": "Surfeando la ola de líneas limpias.",
  "Colar de Conchas": "Collar de Conchas",
  "Achadinhos da praia, com uma estrela-do-mar.":
      "Hallazgos de playa, con una estrella de mar.",
  // --- Seasons of the Passe do Capi (Christmas) ---
  "Vem com o premium do Passe deste mês":
      "Viene con el premium del Pase de este mes",
  "Trilha do Passe do Capi deste mês":
      "En la ruta del Pase de Capi de este mes",
  "Volta no Passe de {mes}": "Vuelve en el Pase de {mes}",
  "Trilha premium liberada! {item} já está no Capi.":
      "¡Ruta premium desbloqueada! Capi ya lleva {item}.",
  "Temporada {tema} · termina em {n} dia":
      "Temporada {tema} · termina en {n} día",
  "Temporada {tema} · termina em {n} dias":
      "Temporada {tema} · termina en {n} días",
  "Ganhe na hora: {item}, {raridade}":
      "Recíbelo al instante: {item}, {raridade}",
  "Ganhe na hora": "Recíbelo al instante",
  "Só neste mês. Depois, é seu para sempre.":
      "Solo este mes. Después, es tuyo para siempre.",
  "Premium: os itens da temporada, mais estrelas e ferramentas. Você vê tudo antes de comprar.": "Premium: los objetos de la temporada, más estrellas y herramientas. Ves todo antes de comprar.",
  "Natal": "Navidad",
  "Gorro de Papai Noel": "Gorro de Papá Noel",
  "Ho-ho-ho! Vem na hora com o Passe de Natal.":
      "¡Jo-jo-jo! Llega al instante con el Pase de Navidad.",
  "Chifres de Rena": "Cuernos de Reno",
  "Para puxar o trenó dos blocos.": "Para tirar del trineo de bloques.",
  "Cachecol Natalino": "Bufanda Navideña",
  "Listrado de vermelho e verde, quentinho.":
      "A rayas rojas y verdes, calentita.",
  "Sininho de Natal": "Campanita de Navidad",
  "Plim-plim a cada linha limpa.": "Tilín-tilín con cada línea limpia.",
  "Vem com o premium do Passe de Natal":
      "Viene con el premium del Pase de Navidad",
  "Trilha premium do Passe de Natal": "Ruta premium del Pase de Navidad",
  "Do Passe do Capi de novembro.": "Del Pase de Capi de noviembre.",
  "janeiro": "enero",
  "fevereiro": "febrero",
  "março": "marzo",
  "abril": "abril",
  "maio": "mayo",
  "junho": "junio",
  "julho": "julio",
  "agosto": "agosto",
  "setembro": "septiembre",
  "outubro": "octubre",
  "novembro": "noviembre",
  "dezembro": "diciembre",
  // --- Wardrobe screen and Today's deals ---
  "{item} é seu! Já está no Capi.": "¡{item} es tuyo! Capi ya lo lleva puesto.",
  "Ofertas do dia": "Ofertas del día",
  "mudam em {h} h {min} min": "cambian en {h} h {min} min",
  "Aparece nas Ofertas do dia, na Loja":
      "Aparece en las Ofertas del día, en la Tienda",
  "{n} prêmio pronto": "{n} premio listo",
  "{n} prêmios prontos": "{n} premios listos",
  "Nível {n}": "Nivel {n}",
  "Vestir": "Vestir",
  "Vestir {item}": "Vestir {item}",
  "Vestindo agora": "Lo lleva puesto",
  "Oferta do dia: {n} estrelas. Faltam {falta}.":
      "Oferta del día: {n} estrellas. Faltan {falta}.",
  "Oferta do dia: {n}": "Oferta del día: {n}",
  "Oferta do dia: {preco}": "Oferta del día: {preco}",
  "{tipo}: {tem} de {total}": "{tipo}: {tem} de {total}",
  "Vestindo": "Puesto",
  "Oferta": "Oferta",
  "Olha as ofertas do dia!": "¡Mira las ofertas del día!",
  "Prêmios da temporada": "Premios de la temporada",
  // --- Wardrobe: slots, rarities and collections (data in wardrobe.dart) ---
  'Cabeça': 'Cabeza',
  'Rosto': 'Cara',
  'Pescoço': 'Cuello',
  'Costas': 'Espalda',
  'Pelagem': 'Pelaje',
  'Comum': 'Común',
  'Raro': 'Raro',
  'Épico': 'Épico',
  'Lendário': 'Legendario',
  'Inverno': 'Invierno',
  'Praia': 'Playa',
  'Arraiá': 'Fiesta Campestre',
  'Gala': 'Gala',
  'Aventura': 'Aventura',

  // --- Items (wardrobe.dart and hats.dart) ---
  'Capacete de Obra': 'Casco de Obra',
  'O clássico capacete amarelo do Capi construtor.':
      'El clásico casco amarillo de Capi constructor.',
  'Chapéu de Palha': 'Sombrero de Paja',
  'Fresco e aconchegante para um dia na praia.':
      'Fresco y cómodo para un día de playa.',
  'Fresco e aconchegante para um dia tranquilo na vila.':
      'Fresco y cómodo para un día tranquilo en la aldea.',
  'Chapéu de Festa': 'Gorro de Fiesta',
  'Colorido, com confetes e pompom.': 'Colorido, con confeti y pompón.',
  'Colorido com confetes e pompom festivo!':
      '¡Colorido, con confeti y pompón festivo!',
  'Touca de Inverno': 'Gorro de Invierno',
  'Quentinha, com pompom.': 'Calentito, con pompón.',
  'Chapéu de Chef': 'Gorro de Chef',
  'Para quem cozinha as melhores combinações.':
      'Para quien cocina las mejores combinaciones.',
  'Para quem cozinha as melhores combinações no tabuleiro.':
      'Para quien cocina las mejores combinaciones del tablero.',
  'Tricórnio Pirata': 'Tricornio Pirata',
  'À caça de estrelas e tesouros pela ilha.':
      'A la caza de estrellas y tesoros por la isla.',
  'Ahoy! À caça de estrelas e tesouros pela ilha.':
      '¡Ahoy! A la caza de estrellas y tesoros por la isla.',
  'Chapéu Caipira': 'Sombrero Campesino',
  'Palha com remendo e fita xadrez: é arraiá!':
      'Paja con parche y cinta a cuadros: ¡es fiesta!',
  'Palha com remendo e fita xadrez.': 'Paja con parche y cinta a cuadros.',
  'Chapéu de Mago': 'Sombrero de Mago',
  'Místico e estrelado.': 'Místico y estrellado.',
  'Místico e estrelado para quem faz mágicas no tabuleiro.':
      'Místico y estrellado para quien hace magia en el tablero.',
  'Coroa Real': 'Corona Real',
  'Dourada e nobre, digna de um rei dos blocos.':
      'Dorada y noble, digna de un rey de los bloques.',
  'Cartola VIP': 'Chistera VIP',
  'Elegância de quem joga sem interrupções.':
      'Elegancia de quien juega sin interrupciones.',
  'Vem com Remover anúncios': 'Viene con Quitar anuncios',
  'Capacete Fundador': 'Casco Fundador',
  'Dourado, com estrela: para quem chegou primeiro.':
      'Dorado, con estrella: para quien llegó primero.',
  'Dourado, com estrela: para quem chegou primeiro à vila.':
      'Dorado, con estrella: para quien llegó primero a la aldea.',
  'Vem com o Pacote Inicial': 'Viene con el Paquete Inicial',
  'Coroa de Estrelas': 'Corona de Estrellas',
  'Brilha como o céu da vila à noite.':
      'Brilla como el cielo de la aldea de noche.',
  'Óculos de Sol': 'Lentes de Sol',
  'Estilo de praia.': 'Estilo playero.',
  'Bigodão': 'Bigotote',
  'Bigode de quadrilha, bem enrolado.': 'Bigote de fiesta, bien enroscado.',
  'Óculos de Coração': 'Lentes de Corazón',
  'Para quem ama montar blocos.': 'Para quien ama armar bloques.',
  'Monóculo': 'Monóculo',
  'Muito chique, com correntinha dourada.':
      'Muy elegante, con cadenita dorada.',
  'Máscara de Herói': 'Máscara de Héroe',
  'O protetor secreto da vila.': 'El protector secreto de la aldea.',
  'Cachecol Listrado': 'Bufanda a Rayas',
  'Vermelho e branco, para os dias frios.':
      'Roja y blanca, para los días fríos.',
  'Gravata-Borboleta': 'Corbatín',
  'Pronto para a festa de gala.': 'Listo para la fiesta de gala.',
  'Lenço Xadrez': 'Pañuelo a Cuadros',
  'O lenço da quadrilha.': 'El pañuelo de la fiesta.',
  'Colar de Flores': 'Collar de Flores',
  'Aloha! Direto da praia.': '¡Aloha! Directo de la playa.',
  'Mochila de Trilha': 'Mochila de Excursión',
  'Cabe um lanche e muitos blocos.': 'Caben una merienda y muchos bloques.',
  'Boia de Patinho': 'Flotador de Patito',
  'Para nadar no lago da vila.': 'Para nadar en el lago de la aldea.',
  'Capa Real': 'Capa Real',
  'Vermelha, com gola de arminho.': 'Roja, con cuello de armiño.',
  'Asinhas de Anjo': 'Alitas de Ángel',
  'Batem de leve quando o Capi fica feliz.':
      'Aletean suavecito cuando Capi está feliz.',
  'Caramelo': 'Caramelo',
  'A cor de sempre do Capi.': 'El color de siempre de Capi.',
  'Chocolate': 'Chocolate',
  'Pelo marrom escuro e macio.': 'Pelaje café oscuro y suave.',
  'Neve': 'Nieve',
  'Branquinho como a neve.': 'Blanquito como la nieve.',
  'Dourado': 'Dorado',
  'Brilha ao sol.': 'Brilla al sol.',
  'Arco-Íris': 'Arcoíris',
  'Todas as cores dos blocos.': 'Todos los colores de los bloques.',
  'Galáxia': 'Galaxia',
  'Pelo azul-noite, cheio de estrelinhas.':
      'Pelaje azul noche, lleno de estrellitas.',
  'Óculos Estrelados': 'Lentes Estrellados',
  'Do Passe do Capi, temporada 1.': 'Del Pase de Capi, temporada 1.',
  'Medalha da Temporada': 'Medalla de Temporada',
  'Colar de Diamante': 'Collar de Diamantes',
  'Brilha a cada combo.': 'Brilla con cada combo.',
  'Mochila a Jato': 'Mochila Propulsora',
  'Para chegar mais rápido à próxima fase.':
      'Para llegar más rápido a la siguiente fase.',

  // --- How to get an item ---
  'Grátis': 'Gratis',
  '{n} estrelas': '{n} estrellas',
  '{n} estrela': '{n} estrella',
  'Complete a coleção {colecao}': 'Completa la colección {colecao}',
  'Trilha premium do Passe do Capi': 'Ruta premium del Pase de Capi',
  'Aparece à venda no Mercado do Capi': 'Sale a la venta en el Mercado de Capi',

  // --- Wardrobe dialog ---
  '{item} é seu!': '¡{item} es tuyo!',
  'Coleção completa! Você ganhou: {itens}.':
      '¡Colección completa! Ganaste: {itens}.',
  'Capi com a roupa escolhida. Toque para trocar o humor':
      'Capi con la ropa elegida. Toca para cambiar su humor',
  'Guarda-Roupa': 'Armario',
  'Guarda-Roupa do Capi': 'Armario de Capi',
  'Fechar': 'Cerrar',
  'Toque num item para provar no Capi.':
      'Toca un objeto para probárselo a Capi.',
  'Equipar': 'Equipar',
  'Equipar {item}': 'Equipar {item}',
  'Tirar': 'Quitar',
  'Tirar {item}': 'Quitar {item}',
  'Em uso': 'En uso',
  'Comprar por {preco}': 'Comprar por {preco}',
  'Comprar {item} por {preco} estrelas': 'Comprar {item} por {preco} estrellas',
  'Faltam {n} estrelas para comprar.':
      'Te faltan {n} estrellas para comprarlo.',
  'Mercado': 'Mercado',
  'Coleções': 'Colecciones',
  'Aba {aba}': 'Pestaña {aba}',
  'Vídeo {feitos} de {total} para {item}.':
      'Video {feitos} de {total} para {item}.',
  'Ou com vídeos: {feitos} de {total}. Volte amanhã para assistir mais.':
      'O con videos: {feitos} de {total}. Vuelve mañana para ver más.',
  'Ou ganhe com vídeos: {feitos}/{total}':
      'O gánalo con videos: {feitos}/{total}',
  'Ver vídeo para ganhar {item}: {feitos} de {total}':
      'Ver video para ganar {item}: {feitos} de {total}',
  'Pagamento pendente: o item chega quando ele for aprovado.':
      'Pago pendiente: el objeto llega cuando se apruebe.',
  'Não deu para comprar agora. Tente de novo mais tarde.':
      'No se pudo comprar ahora. Inténtalo de nuevo más tarde.',
  'Ofertas de hoje · mudam em {h} h {min} min':
      'Ofertas de hoy · cambian en {h} h {min} min',
  'O pagamento é feito pela App Store. Nada aqui é sorteio: você sempre sabe o que está comprando.': 'El pago se hace con la App Store. Nada aquí es al azar: siempre sabes lo que compras.',
  'A loja não respondeu agora. Tente de novo daqui a pouco.':
      'La tienda no respondió ahora. Inténtalo de nuevo en un rato.',
  'Loja sem resposta agora': 'Tienda sin respuesta ahora',
  'Conectando à loja...': 'Conectando con la tienda...',
  'A App Store não respondeu agora. Confira a internet e tente de novo.': 'La App Store no respondió ahora. Revisa tu conexión e inténtalo de nuevo.',
  'O Google Play não respondeu agora. Confira a internet e tente de novo.': 'Google Play no respondió ahora. Revisa tu conexión e inténtalo de nuevo.',
  'À venda no app Android': 'A la venta en la app de Android',
  'de {preco}': 'antes {preco}',
  'Todo dia tem ofertas novas, na mesma ordem para todos: '
          'nada é sorteado.':
      'Cada día hay ofertas nuevas, en el mismo orden para todos: '
      'nada es al azar.',
  'Seu': 'Tuyo',
  'Comprar {item} por {preco}': 'Comprar {item} por {preco}',
  'Junte todos os itens de uma coleção e ganhe o prêmio dela.':
      'Junta todos los objetos de una colección y gana su premio.',
  'Coleção {nome}: {tem} de {total}. Prêmio: {premio}, ganho':
      'Colección {nome}: {tem} de {total}. Premio: {premio}, ganado',
  'Coleção {nome}: {tem} de {total}. Prêmio: {premio}':
      'Colección {nome}: {tem} de {total}. Premio: {premio}',
  'Prêmio: {premio} ({raridade})': 'Premio: {premio} ({raridade})',
  'em uso': 'en uso',
  'seu': 'tuyo',
  'bloqueado': 'bloqueado',
  'EM USO': 'EN USO',

  // --- Passe do Capi ---
  '{n} martelo': '{n} martillo',
  '{n} martelos': '{n} martillos',
  '{n} pá': '{n} pala',
  '{n} pás': '{n} palas',
  '{n} troca de peças': '{n} cambio de piezas',
  '{n} trocas de peças': '{n} cambios de piezas',
  '{n} giro': '{n} giro',
  '{n} giros': '{n} giros',
  'Você ganhou: {premio}!': '¡Ganaste: {premio}!',
  'Trilha premium liberada! Pegue seus prêmios.':
      '¡Ruta premium desbloqueada! Toma tus premios.',
  'Pagamento pendente: a trilha libera quando ele for aprovado.':
      'Pago pendiente: la ruta se desbloquea cuando se apruebe.',
  'Passe do Capi': 'Pase de Capi',
  'Temporada {t} · termina em {n} dia': 'Temporada {t} · termina en {n} día',
  'Temporada {t} · termina em {n} dias': 'Temporada {t} · termina en {n} días',
  'Nível {n} de {total}': 'Nivel {n} de {total}',
  'Passe completo nesta temporada!': '¡Pase completo esta temporada!',
  'Cada estrela ganha jogando vale 1 ponto: '
          '{feitos}/{total} para o próximo nível.':
      'Cada estrella ganada jugando vale 1 punto: '
      '{feitos}/{total} para el siguiente nivel.',
  'Premium': 'Premium',
  'A trilha premium sai no app Android (Google Play).':
      'La ruta premium está en la app de Android (Google Play).',
  'Premium: 1 lendário exclusivo, 2 raros exclusivos, 140 estrelas e '
          'ferramentas. Você vê tudo antes de comprar.':
      'Premium: 1 legendario exclusivo, 2 raros exclusivos, 140 estrellas y '
      'herramientas. Ves todo antes de comprar.',
  'Abrindo…': 'Abriendo…',
  'Premium · {preco} (lançamento)': 'Premium · {preco} (lanzamiento)',
  'Liberar premium · {preco}': 'Desbloquear premium · {preco}',
  'Liberar a trilha premium do Passe por {preco}':
      'Desbloquear la ruta premium del Pase por {preco}',
  'já pego': 'reclamado',
  'pegar': 'reclamar',
  'nível {n}': 'nivel {n}',
  'Nível {n} premium: {premio}, {estado}':
      'Nivel {n} premium: {premio}, {estado}',
  'Nível {n} grátis: {premio}, {estado}':
      'Nivel {n} gratis: {premio}, {estado}',

  // --- Shop ---
  'Remover anúncios': 'Quitar anuncios',
  'Sem anúncios entre fases, para sempre. De presente: a Cartola VIP.':
      'Sin anuncios entre fases, para siempre. De regalo: la Chistera VIP.',
  'Pacote Inicial': 'Paquete Inicial',
  'Sem anúncios + 500 estrelas + Capacete Fundador + Cartola VIP + kit de ferramentas.': 'Sin anuncios + 500 estrellas + Casco Fundador + Chistera VIP + kit de herramientas.',
  'Presente para os Fundadores!': '¡Un regalo para los Fundadores!',
  'O Pacote Inicial ficou maior, e quem já tinha comprado ganha a diferença: +{n} estrelas, a Cartola VIP e um kit de ferramentas. Obrigado por apoiar o CapiBlocks!': 'El Paquete Inicial creció, y quien ya lo había comprado recibe la diferencia: +{n} estrellas, la Chistera VIP y un kit de herramientas. ¡Gracias por apoyar CapiBlocks!',
  '150 estrelas': '150 estrellas',
  '400 estrelas': '400 estrellas',
  '1.000 estrelas': '1.000 estrellas',
  'Kit de ferramentas': 'Kit de herramientas',
  '3 martelos, 3 pás e 3 trocas de peças.':
      '3 martillos, 3 palas y 3 cambios de piezas.',
  'Passe do Capi premium': 'Pase de Capi premium',
  'Item lendário do Capi.': 'Objeto legendario de Capi.',
  'Pelagem Arco-Íris': 'Pelaje Arcoíris',
  'Pelagem Galáxia': 'Pelaje Galaxia',
  'Pronto! {produto} é seu.': '¡Listo! {produto} es tuyo.',
  'Pagamento pendente. Assim que for aprovado, entregamos na hora.':
      'Pago pendiente. En cuanto se apruebe, te lo entregamos.',
  'Não deu certo agora. Tente de novo.': 'No funcionó. Inténtalo de nuevo.',
  'A loja não está disponível agora. Tente mais tarde.':
      'La tienda no está disponible ahora. Inténtalo más tarde.',
  'Pronto! Suas compras foram verificadas.':
      '¡Listo! Tus compras fueron verificadas.',
  'Loja do Capi': 'Tienda de Capi',
  'Você tem {n} estrelas': 'Tienes {n} estrellas',
  'Sem anúncios entre fases': 'Sin anuncios entre fases',
  'Obrigado por apoiar o CapiBlocks!': '¡Gracias por apoyar CapiBlocks!',
  'Abrir o Passe do Capi': 'Abrir el Pase de Capi',
  'Premium liberado nesta temporada. Toque para ver.':
      'Premium desbloqueado esta temporada. Toca para ver.',
  'Trilha premium da temporada: {preco}. Toque para ver.':
      'Ruta premium de la temporada: {preco}. Toca para ver.',
  'Abrir o Mercado do Capi': 'Abrir el Mercado de Capi',
  'Mercado do Capi': 'Mercado de Capi',
  'Hoje: {item} (lendário). Ofertas novas todo dia.':
      'Hoy: {item} (legendario). Ofertas nuevas cada día.',
  'Estrelas': 'Estrellas',
  'Restaurar compras': 'Restaurar compras',
  'Verificando…': 'Verificando…',
  'Recupere o que você já comprou': 'Recupera lo que ya compraste',
  'Nenhuma compra para restaurar nesta conta. Estrelas, Kit, Cofrinho '
          'e Passe são usados na hora e não voltam.':
      'No hay compras para restaurar en esta cuenta. Las estrellas, el Kit, '
      'la Alcancía y el Pase se usan al momento y no vuelven.',
  'Pronto! {n} compra restaurada.': '¡Listo! {n} compra restaurada.',
  'Pronto! {n} compras restauradas.': '¡Listo! {n} compras restauradas.',
  'O pagamento é feito pelo Google Play. Nada aqui é sorteio: '
          'você sempre sabe o que está comprando.':
      'El pago se hace con Google Play. Nada aquí es al azar: '
      'siempre sabes lo que compras.',
  'Oferta de boas-vindas: acaba em {n} dias':
      'Oferta de bienvenida: termina en {n} días',
  'Oferta de boas-vindas: acaba em {n} h':
      'Oferta de bienvenida: termina en {n} h',

  // --- Piggy bank and offers ---
  'Cofrinho do Capi': 'Alcancía del Capi',
  'Quebre o cofrinho e leve todas as estrelas guardadas.':
      'Rompe la alcancía y llévate todas las estrellas guardadas.',
  'Cheio! Quebre para levar tudo.': '¡Llena! Rómpela para llevarte todo.',
  'Cada estrela que você ganha jogando, o Capi guarda outra aqui.':
      'Por cada estrella que ganas jugando, el Capi guarda otra aquí.',
  '{n} de {max} estrelas guardadas': '{n} de {max} estrellas guardadas',
  'Quebrar o cofrinho por {preco}': 'Romper la alcancía por {preco}',
  'Quebrar: {n} ★ por {preco}': 'Romper: {n} ★ por {preco}',
  'Junte {n} para quebrar': 'Junta {n} para romperla',
  'Oferta de boas-vindas': 'Oferta de bienvenida',
  '100 estrelas + 1 martelo, 1 pá e 1 troca de peças. Só uma vez.':
      '100 estrellas + 1 martillo, 1 pala y 1 cambio de piezas. Solo una vez.',
  'Um presente de boas-vindas!': '¡Un regalo de bienvenida!',
  '{n} estrelas + 1 martelo, 1 pá e 1 troca de peças por só {preco}. Oferta única, por 48 horas.': '{n} estrellas + 1 martillo, 1 pala y 1 cambio de piezas por solo {preco}. Oferta única, por 48 horas.',
  'Ver oferta': 'Ver oferta',
  'Ou complete agora: {n} ★ por {preco}':
      'O complétalo ahora: {n} ★ por {preco}',
  'Oba! Agora dá para construir.': '¡Bien! Ahora puedes construirlo.',

  // --- Ads (test placeholders and messages) ---
  'Anúncio com recompensa (teste)': 'Anuncio con recompensa (prueba)',
  'Anúncio entre fases (teste)': 'Anuncio entre fases (prueba)',
  'Nenhum vídeo disponível agora. Tente de novo daqui a pouco.':
      'No hay videos disponibles ahora. Inténtalo de nuevo en un rato.',
  'Carregando vídeo': 'Cargando video',
  // --- Shop: what App Review needs to find each purchase ---
  'Não deu para verificar suas compras agora. Tente de novo.':
      'No se pudieron verificar tus compras ahora. Inténtalo de nuevo.',
  'Oferta por tempo limitado: acaba em {n} dias':
      'Oferta por tiempo limitado: termina en {n} días',
  'Oferta por tempo limitado: acaba em {n} h':
      'Oferta por tiempo limitado: termina en {n} h',
  '{produto}: já é seu': '{produto}: ya es tuyo',
  'Veio no Pacote Inicial: sem anúncios entre fases. '
          'Obrigado por apoiar o CapiBlocks!':
      'Incluido en el Paquete Inicial: sin anuncios entre fases. '
      '¡Gracias por apoyar CapiBlocks!',
  'Sem anúncios entre fases. Obrigado por apoiar o CapiBlocks!':
      'Sin anuncios entre fases. ¡Gracias por apoyar CapiBlocks!',
  'Falta {n} estrela para poder quebrar (mínimo {min}).':
      'Falta {n} estrella para poder romperla (mínimo {min}).',
  'Faltam {n} estrelas para poder quebrar (mínimo {min}).':
      'Faltan {n} estrellas para poder romperla (mínimo {min}).',
  'Cofrinho do Capi, {preco}: falta {n} estrela para quebrar':
      'Alcancía del Capi, {preco}: falta {n} estrella para romperla',
  'Cofrinho do Capi, {preco}: faltam {n} estrelas para quebrar':
      'Alcancía del Capi, {preco}: faltan {n} estrellas para romperla',
  'Quebrar por {preco} com {n} ★': 'Romper por {preco} con {n} ★',
  'Nada aqui é sorteio: você sempre sabe o que está comprando.':
      'Nada aquí es al azar: siempre sabes lo que estás comprando.',
  'A loja não respondeu agora. Toque no botão para tentar de novo.':
      'La tienda no respondió ahora. Toca el botón para intentarlo de nuevo.',
};
