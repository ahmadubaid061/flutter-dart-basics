class Book {
  final String title;
  final String urduTitle;
  final String author;
  final int price; // sample price in rupees
  final String image;

  const Book({
    required this.title,
    required this.urduTitle,
    required this.author,
    required this.price,
    required this.image,
  });
}

const List<Book> books = [
  Book(
    title: 'Peer-e-Kamil',
    urduTitle: 'پیرِ کامل',
    author: 'Umera Ahmed',
    price: 1200,
    image: 'assets/images/peer_e_kamil.jpg',
  ),
  Book(
    title: 'Raja Gidh',
    urduTitle: 'راجہ گدھ',
    author: 'Bano Qudsia',
    price: 950,
    image: 'assets/images/raja_gidh.jpg',
  ),
  Book(
    title: 'Udaas Naslain',
    urduTitle: 'اداس نسلیں',
    author: 'Abdullah Hussein',
    price: 1400,
    image: 'assets/images/udaas_naslain.jpg',
  ),
  Book(
    title: 'Aangan',
    urduTitle: 'آنگن',
    author: 'Khadija Mastoor',
    price: 850,
    image: 'assets/images/aangan.jpg',
  ),
  Book(
    title: 'Umrao Jan Ada',
    urduTitle: 'امراؤ جان ادا',
    author: 'Mirza Hadi Ruswa',
    price: 700,
    image: 'assets/images/umrao_jan_ada.jpg',
  ),
  Book(
    title: 'Mirat-ul-Uroos',
    urduTitle: 'مراۃ العروس',
    author: 'Deputy Nazir Ahmed',
    price: 600,
    image: 'assets/images/mirat_ul_uroos.jpg',
  ),
];
