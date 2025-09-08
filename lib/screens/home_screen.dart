import 'dart:async'; // 👈 needed for Timer
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // ✅ keep inside state class
  late PageController _pageController;
  int _currentBanner = 0;

  List<dynamic> featured = [];
  List<dynamic> popular = [];
  bool isLoading = true;

final List<Map<String, String>> banners = [
  {
    "text": "Get Winter Discount\n20% Off\nFor Children",
    "image": "https://picsum.photos/400/200?random=1"
  },
  {
    "text": "Summer Sale\nUp to 50% Off",
    "image": "https://picsum.photos/400/200?random=2"
  },
  {
    "text": "New Arrivals\nShop Now",
    "image": "https://picsum.photos/400/200?random=3"
  },
  {
    "text": "Exclusive Deals\nMembers Only",
    "image": "https://picsum.photos/400/200?random=4"
  },
  {
    "text": "Trending Products\nCheck Today",
    "image": "https://picsum.photos/400/200?random=5"
  },
];


  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    fetchProducts();

    // ✅ Auto scroll banners every 5 sec
    Future.delayed(Duration.zero, () {
      Timer.periodic(const Duration(seconds: 5), (timer) {
        if (_pageController.hasClients) {
          int nextPage = (_currentBanner + 1) % banners.length;
          _pageController.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose(); // ✅ correct place to dispose
    super.dispose();
  }

  Future<void> fetchProducts() async {
    try {
      final response =
          await http.get(Uri.parse("https://fakestoreapi.com/products"));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          featured = data.take(3).toList();
          popular = data.skip(3).take(3).toList();
          isLoading = false;
        });
      } else {
        throw Exception("Failed to load products");
      }
    } catch (e) {
      print("Error fetching products: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // ✅ Drawer only
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text("John William"),
              accountEmail: Text("john@example.com"),
              currentAccountPicture: CircleAvatar(
                backgroundImage: NetworkImage("https://via.placeholder.com/150"),
              ),
              decoration: BoxDecoration(color: Colors.blue),
            ),
            ListTile(
              leading: Icon(Icons.home),
              title: Text("Home"),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: Icon(Icons.favorite),
              title: Text("Favorites"),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: Icon(Icons.shopping_cart),
              title: Text("Cart"),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: Icon(Icons.person),
              title: Text("Profile"),
              onTap: () => Navigator.pop(context),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.logout),
              title: Text("Logout"),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),

      // ✅ AppBar will show hamburger icon automatically
      appBar: AppBar(
        backgroundColor: Colors.white, // always pure white
        elevation: 0,
        scrolledUnderElevation: 0, // fixes half-white scroll issue
        title: Text(
          "E-Shop",
          style: TextStyle(color: Colors.black),
        ),
        iconTheme: IconThemeData(color: Colors.black),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12, bottom: 6),
            child: Container(
              padding: EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                  ),
                ],
              ),
              child: IconButton(
                icon: Icon(Icons.shopping_bag_rounded, color: Colors.blue),
                onPressed: () {
                  print("Cart clicked");
                },
              ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                      // ✅ Banner Carousel
                    SizedBox(
                      height: 160,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: banners.length,
                        onPageChanged: (index) {
                          setState(() => _currentBanner = index);
                        },
                        itemBuilder: (context, index) {
                          final banner = banners[index];
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: Colors.deepPurpleAccent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Text(
                                  banner["text"]!,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 18),
                                ),
                                Image.network(
                                  banner["image"]!,
                                  height: 120,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                      // ✅ Dots Indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        banners.length,
                        (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          width: _currentBanner == index ? 12 : 8,
                          height: _currentBanner == index ? 12 : 8,
                          decoration: BoxDecoration(
                            color: _currentBanner == index
                                ? Colors.blue
                                : Colors.grey,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),

                    // ✅ Categories Section
                    SizedBox(
                      height: 100,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _buildCategory(Icons.phone_iphone, "Electronics"),
                          _buildCategory(Icons.checkroom, "Fashion"),
                          _buildCategory(Icons.chair, "Furniture"),
                          _buildCategory(Icons.sports_basketball, "Sports"),
                          _buildCategory(Icons.book, "Books"),
                          _buildCategory(Icons.watch, "Watches"),
                         
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                  
                  

                  

                    const SizedBox(height: 20),

                    // Featured Products
                    _buildSection("Flash Sales", featured),
                    const SizedBox(height: 20),
                    _buildSection("Most Popular", popular),
                      const SizedBox(height: 10),
                    // ✅ More Items Section
const SizedBox(height: 15),
Text(
  "More Items",
  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
),
const SizedBox(height: 12),
GridView.builder(
  shrinkWrap: true,
  physics: NeverScrollableScrollPhysics(),
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2, // 2 per row
    mainAxisSpacing: 12,
    crossAxisSpacing: 12,
    childAspectRatio: 0.9, // 👈 smaller height like Daraz
  ),
  itemCount: (featured + popular).length,
  itemBuilder: (context, index) {
    final product = (featured + popular)[index];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // smaller image
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.network(
              product["image"],
              height: 100, // 👈 smaller height
              width: double.infinity,
              fit: BoxFit.contain,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(6.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product["title"],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text("\$${product["price"]}",
                    style: const TextStyle(
                        fontSize: 13,
                        color: Colors.blue,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  },
),


                  ],
                ),
              ),
              
      ),
    );
    
  }
  

  Widget _buildSection(String title, List<dynamic> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            const Text("See All", style: TextStyle(color: Colors.blue)),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            itemBuilder: (context, index) {
              final product = items[index];
              return Container(
                width: 150,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 5,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(16)),
                      child: Image.network(
                        product["image"],
                        height: 120,
                        width: 150,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(product["title"],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text("\$${product["price"]}",
                              style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.blue,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ✅ Category builder function outside the class
Widget _buildCategory(IconData icon, String name) {
  return Container(
    width: 80,
    margin: const EdgeInsets.only(right: 12),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 28, color: Colors.blue),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}
