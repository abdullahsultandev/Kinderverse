class SpeechItem {
  final String label;
  final String imageAsset;

  const SpeechItem({required this.label, required this.imageAsset});
}

// Sample items — replace or extend these with your own assets later.
const List<SpeechItem> speechItems = [
  
  SpeechItem(label: 'Car', imageAsset: 'assets/images/car.png'),
  SpeechItem(label: 'Bus', imageAsset: 'assets/images/bus.png'),

  // Daily objects (relatable)
  SpeechItem(label: 'Ball', imageAsset: 'assets/images/ball.png'),
  SpeechItem(label: 'Cup', imageAsset: 'assets/images/cup.png'),

  // Animals (placed later)
  SpeechItem(label: 'Dog', imageAsset: 'assets/images/dog.png'),
  SpeechItem(label: 'Cat', imageAsset: 'assets/images/cat.png'),

  // Nature (bright & calm)
  SpeechItem(label: 'Sun', imageAsset: 'assets/images/sun.png'),
  SpeechItem(label: 'Flower', imageAsset: 'assets/images/flower.png'),

  // Fruits (last)
  SpeechItem(label: 'Apple', imageAsset: 'assets/images/apple1.png'),
  SpeechItem(label: 'Banana', imageAsset: 'assets/images/banana1.png'),
];
