class PersonProfile {
  final String name;
  final String title;
  final String imageUrl;
  final String bio;
  final String summary;
  final String? email;
  final String? tel;
  final String? orcid;
  final String? scholar;

  const PersonProfile({
    required this.name,
    required this.title,
    required this.imageUrl,
    required this.bio,
    required this.summary,
    this.email,
    this.tel,
    this.orcid,
    this.scholar,
  });
}

const List<PersonProfile> leadershipProfiles = [
  PersonProfile(
    name: 'Dr. Ebenezer Gyampoh Amoah',
    title: 'President',
    imageUrl: 'assets/images/profile/ebenezer.jpg',
    summary:
        'Geographer leading environmental governance and sustainability research at GREAT Research Hub.',
    bio:
        'Dr. Ebenezer Gyampoh Amoah is the president at the GREAT Research Hub. He is a Geographer whose work examines how environmental and sustainability challenges are assembled, contested, and governed through relations between people, institutions, technologies, and materials, with a strong empirical focus on e-waste. He holds a PhD in Geography from Northumbria University, Newcastle upon Tyne, United Kingdom. He also holds an MSc in Environmental Partnership Management (now renamed MSc Sustainability Transitions) from the University of Aberdeen, Scotland, United Kingdom, and a BA in Geography from Kwame Nkrumah University of Science and Technology (KNUST), Kumasi, Ghana. His research interests centre on waste management, sustainability transitions, climate change and urban planning. He has experience producing and communicating research across environmental governance and sustainability themes.',
    email: 'edibuamoah2@gmail.com',
    orcid: 'https://orcid.org/0000-0003-0589-7884',
    scholar:
        'https://scholar.google.com/citations?user=PcrxM_cAAAAJ&hl=en&oi=ao',
  ),
  PersonProfile(
    name: 'Kwame Anokye',
    title: 'Vice President',
    imageUrl: 'assets/images/profile/kwame.jpeg',
    summary:
        'Researcher focused on sustainable waste management, agroecology, and African environmental systems.',
    bio:
        'Kwame Anokye is the current Vice President of GREAT Research Hub. He is pursuing PhD in Forage Science at Gansu Agricultural University, China. His research focuses on sustainable waste management, agroecology, restoration ecology and the conservation of natural resources through Indigenous Traditional Knowledge. He holds an MPhil in Environmental Science and integrates environmental sustainability, biodiversity conservation, and food security, with a strong emphasis on African agricultural and environmental systems. His current work investigates endophyte-seed interactions that enhance plant survival under abiotic stress.',
    email: 'anokyekwame73@gmail.com',
    tel: '+233 545566564',
    orcid: 'https://orcid.org/0000-0002-1242-229X',
    scholar: 'https://scholar.google.com/citations?user=OW6dO5oAAAAJ&hl=en',
  ),
  PersonProfile(
    name: 'Stephen Sodoke',
    title: 'Director of Research and Stakeholder Affairs',
    imageUrl: 'assets/images/profile/stephen.jpeg',
    summary:
        'Director linking research, policy, and community engagement on energy and environmental issues.',
    bio:
        'Stephen Sodoke is Director of Research and Stakeholder Affairs at the GREAT Research Hub and a PhD candidate in the School of Arts and Social Sciences at the University of Sydney. His doctoral research examines energy poverty, just energy transition, and informal energy economies in urban sub-Saharan Africa, with an empirical focus on Ghana. At the GREAT Research Hub he leads work that links research, policy, and community engagement on energy access, environmental management, and livelihoods.\n\n'
        'He holds a Master\'s degree in Population and Development from the National Research University Higher School of Economics, Moscow, and an MPhil in Geographic Information Systems from Kwame Nkrumah University of Science and Technology, Kumasi. His methodological work draws on Q methodology, GIS and remote sensing, Google Earth Engine, and qualitative analysis. His research has appeared in Energy Research and Social Science, Energy Policy and Environmental and Sustainability Indicators. He is a student member of the Australian Institute of Energy and the Energy Institute, London.\n\n'
        'His wider interests cover climate change, waste management, urban sustainability, and environmental governance in Ghana and the Global South.',
    email: 'ssod0541@uni.sydney.edu.au',
    tel: '+614068654114',
    orcid: 'https://orcid.org/0000-0002-1249-7232',
  ),
];
