class QuoteService {
  static const List<String> _quotes = [
    "The secret of getting ahead is getting started.",
    "Small daily improvements lead to stunning results.",
    "Discipline is choosing between what you want now and what you want most.",
    "Focus on being productive instead of busy.",
    "Success is the sum of small efforts repeated daily.",
    "The future depends on what you do today.",
    "Don't watch the clock; do what it does. Keep going.",
    "Well begun is half done.",
    "You don't have to be great to start, but you have to start to be great.",
    "The expert in anything was once a beginner.",
    "Push yourself, because no one else is going to do it for you.",
    "Great things never come from comfort zones.",
    "Dream it. Wish it. Do it.",
    "Success doesn't just find you. You have to go out and get it.",
    "The harder you work for something, the greater you'll feel when you achieve it.",
    "Dream bigger. Do bigger.",
    "Don't stop when you're tired. Stop when you're done.",
    "Wake up with determination. Go to bed with satisfaction.",
    "Do something today that your future self will thank you for.",
    "Little things make big days.",
    "It's going to be hard, but hard does not mean impossible.",
    "Don't wait for opportunity. Create it.",
    "Sometimes we're tested not to show our weaknesses, but to discover our strengths.",
    "The key to success is to focus on goals, not obstacles.",
    "Believe you can and you're halfway there.",
    "Learning never exhausts the mind.",
    "The beautiful thing about learning is that no one can take it away from you.",
    "Study hard what interests you the most.",
    "Education is the passport to the future.",
    "An investment in knowledge pays the best interest.",
    "The expert in anything was once a beginner who refused to give up.",
    "Strive for progress, not perfection.",
    "Your only limit is your mind.",
    "A little progress each day adds up to big results.",
    "Consistency is what transforms average into excellence.",
    "Motivation gets you going, discipline keeps you growing.",
    "Every accomplishment starts with the decision to try.",
    "Difficult roads often lead to beautiful destinations.",
    "Stay focused and never give up.",
    "You are capable of more than you know.",
  ];

  String getTodayQuote() {
    final now = DateTime.now();
    final dayOfYear = int.parse(
      '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}',
    );
    final index = dayOfYear % _quotes.length;
    return _quotes[index];
  }
}