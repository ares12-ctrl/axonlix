import 'package:axonelix/models/flashcard.dart';
import 'package:axonelix/view/Widgets/timerwidget.dart';
import 'package:axonelix/view/flashcard%20pages/flashcard_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flip_card/flip_card.dart';

class FlashcardslessonPage extends StatefulWidget {
  final int lessonId;

  FlashcardslessonPage({super.key, required this.lessonId});

  @override
  _FlashcardsPageState createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends State<FlashcardslessonPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FlashcardlessonController _flashcardController = Get.put(
    FlashcardlessonController(),
  );

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
 


    // ضمان استدعاء الجلب بعد أول إطار
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _flashcardController.getFlashcards(lessonId: widget.lessonId);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    Get.delete<FlashcardlessonController>(force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Color(0xFFF3F6FA),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: Column(
          children: [
            TimerWidget(),
            const Text(
              'FLASHCARDS',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            
          ],
        ),
        centerTitle: true,
        actions: [
          Builder(
            builder: (context) {
              return IconButton(
                icon: const Icon(Icons.menu, color: Colors.black),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.black,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'My Deck'),
            Tab(text: 'Admin Deck'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [MyDeckTab(), AdminDeckTab()],
      ),
    );
  }
}

class MyDeckTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<FlashcardlessonController>(
      builder: (controller) {
        if (controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.error != null) {
          return Center(child: Text('Error: ${controller.error}'));
        }


        final filteredUserFlashcards = controller.filteredFlashcards
            .where((card) => card.ownerType == 'user')
            .toList();

        return Scaffold(
          backgroundColor: Color(0xFFF3F6FA),
          resizeToAvoidBottomInset: true,
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (value) {
                          controller.applyFilter(value);
                        },
                        decoration: InputDecoration(
                          hintText: 'Search to study',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.grey[200],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      onPressed: () {
                        controller.applyFilter("");
                      },
                      icon: const Icon(Icons.filter_list, color: Colors.white),
                      label: const Text(
                        'Filter',
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: filteredUserFlashcards.isEmpty
                      ? const Center(
                          child: Text(
                            'No flashcards available in your deck.',
                            style:
                                TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(16.0),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16.0,
                            mainAxisSpacing: 16.0,
                            childAspectRatio: 0.8,
                          ),
                          itemCount: filteredUserFlashcards.length,
                          itemBuilder: (context, index) {
                            final card = filteredUserFlashcards[index];
                            return GestureDetector(
                              onTap: () {
                                FocusScope.of(context).unfocus();
                                Get.to(() => DeckViewPage(
                                    cards: [card], isAdminCard: false));
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF46A9E0),
                                      Color(0xFF46A9E0)
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.folder_copy_sharp,
                                        size: 50,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        card.question,
                                        textAlign: TextAlign.center,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AdminDeckTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<FlashcardlessonController>(
      builder: (controller) {
        if (controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.error != null) {
          return Center(child: Text('Error: ${controller.error}'));
        }


        final filteredAdminFlashcards = controller.filteredFlashcards
            .where((card) => card.ownerType != 'user')
            .toList();

        return Scaffold(
          backgroundColor: Color(0xFFF3F6FA),
          resizeToAvoidBottomInset:false,
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (value) {
                          controller.applyFilter(value);
                        },
                        decoration: InputDecoration(
                          hintText: 'Search to study',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.grey[200],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      onPressed: () {
                        controller.applyFilter("");
                      },
                      icon: const Icon(Icons.filter_list, color: Colors.white),
                      label: const Text(
                        'Filter',
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: filteredAdminFlashcards.isEmpty
                      ? const Center(
                          child: Text(
                            'No flashcards available in the admin deck.',
                            style:
                                TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(16.0),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16.0,
                            mainAxisSpacing: 16.0,
                            childAspectRatio: 0.8,
                          ),
                          itemCount: filteredAdminFlashcards.length,
                          itemBuilder: (context, index) {
                            final card = filteredAdminFlashcards[index];
                            return GestureDetector(
                              onTap: () {
                                FocusScope.of(context).unfocus();
                                Get.to(() => DeckViewPage(
                                    cards: [card], isAdminCard: true));
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF29C4B8),
                                      Color(0xFF0E7760)
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.collections_bookmark,
                                        size: 40,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(height: 16),
                                      Expanded(
                                        child: SingleChildScrollView(
                                          child: Html(
                                            data: card.question,
                                            style: {
                                              "*": Style(
                                                color: Colors.white,
                                                textAlign: TextAlign.center,
                                                fontSize: FontSize(16),
                                                fontWeight: FontWeight.w500,
                                              ),
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class DeckViewPage extends StatefulWidget {
  final List<Flashcard> cards;
  final bool isAdminCard;
  DeckViewPage({required this.cards, this.isAdminCard = false});

  @override
  _DeckViewPageState createState() => _DeckViewPageState();
}

class _DeckViewPageState extends State<DeckViewPage> {
  int _currentIndex = 0;
  late List<Flashcard> _cards;
  final FlashcardlessonController _flashcardController = Get.find();
  final GlobalKey<FlipCardState> cardKey = GlobalKey<FlipCardState>();

  @override
  void initState() {
    super.initState();
    _cards = List.from(widget.cards);
  }

  void _editCard(Flashcard card) {
    final TextEditingController answerController = TextEditingController(
      text: card.answer,
    );
    showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height * 0.4,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Edit Flashcard',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: answerController,
                  maxLines: 3,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: "Enter new answer",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Colors.blueAccent),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        await _flashcardController.updateFlashcard(
                          card.id,
                          answerController.text,
                          card.lesson,
                        );
                        Get.back(); // Go back to deck list to see changes
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      child: const Text('Update'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cards.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('Deck')),
        body: Center(child: Text("This deck is empty.")),
      );
    }
    final card = _cards[_currentIndex];
    return Scaffold(
      backgroundColor: Color(0xFFF3F6FA),
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: Color(0xFFF3F6FA),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: Column(
          children: [
            const Text(
              'FLASHCARDS',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
            const Text(
              'Choose what you want to do Today',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Builder(
            builder: (context) {
              return IconButton(
                icon: const Icon(Icons.menu, color: Colors.black),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: Colors.blue.withOpacity(0.2),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.15),
                    spreadRadius: 1,
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  SizedBox(height: 20),
                  Container(
                    constraints: BoxConstraints(minHeight: 150, maxHeight: 300),
                    child: FlipCard(
                      key: cardKey,
                      flipOnTouch: false,
                      front: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: SingleChildScrollView(
                            child: Html(
                              data: card.question,
                            ),
                          ),
                        ),
                      ),
                      back: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: SingleChildScrollView(
                            child: Html(
                              data: card.answer,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () => cardKey.currentState?.toggleCard(),
                    child: Text(
                      'Flip The Card',
                      style: TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF29C4B8),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 30),
            // إخفاء أزرار Edit و Delete للكاردات الخاصة بالأدمن
            if (!widget.isAdminCard)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _editCard(card),
                    icon: Icon(Icons.edit, size: 18),
                    label: Text("Edit"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Get.defaultDialog(
                        title: "Delete Card",
                        backgroundColor: Colors.white,
                        titleStyle: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                        middleText:
                            "Are you sure you want to delete this card? This action cannot be undone.",
                        confirm: ElevatedButton(
                          onPressed: () {
                            _flashcardController.deleteFlashcard(card.id);
                            Get.back(); // Close dialog
                            Get.back(); // Go back from DeckViewPage
                          },
                          child: Text("Delete"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        cancel: TextButton(
                          onPressed: () => Get.back(),
                          child: Text(
                            "Cancel",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                        radius: 15,
                      );
                    },
                    icon: Icon(Icons.delete, size: 18),
                    label: Text("Delete"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
