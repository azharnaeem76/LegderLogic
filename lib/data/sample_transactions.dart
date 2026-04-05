import '../models/transaction.dart';

List<Transaction> getSampleTransactions() {
  final now = DateTime.now();
  final y = now.year;
  final m = now.month;

  return [
    Transaction(title: 'Monthly Salary', amount: 5200.00, category: 'Income', date: DateTime(y, m, 1), type: 'income', note: 'Main job'),
    Transaction(title: 'Freelance Project', amount: 850.00, category: 'Income', date: DateTime(y, m, 5), type: 'income', note: 'Web design gig'),
    Transaction(title: 'Grocery Store', amount: 67.43, category: 'Food', date: DateTime(y, m, 2), type: 'expense'),
    Transaction(title: 'Starbucks Coffee', amount: 5.75, category: 'Food', date: DateTime(y, m, 2), type: 'expense'),
    Transaction(title: 'Uber ride to office', amount: 18.50, category: 'Transport', date: DateTime(y, m, 3), type: 'expense'),
    Transaction(title: 'Netflix Subscription', amount: 15.99, category: 'Entertainment', date: DateTime(y, m, 3), type: 'expense'),
    Transaction(title: 'Electric Bill', amount: 89.00, category: 'Bills', date: DateTime(y, m, 4), type: 'expense', note: 'Higher than usual'),
    Transaction(title: 'Amazon - Headphones', amount: 45.99, category: 'Shopping', date: DateTime(y, m, 5), type: 'expense'),
    Transaction(title: 'Gym Membership', amount: 39.99, category: 'Health', date: DateTime(y, m, 1), type: 'expense'),
    Transaction(title: 'Chipotle Lunch', amount: 12.85, category: 'Food', date: DateTime(y, m, 6), type: 'expense'),
    Transaction(title: 'Gas Station Fill-up', amount: 52.30, category: 'Transport', date: DateTime(y, m, 7), type: 'expense'),
    Transaction(title: 'Internet Bill', amount: 65.00, category: 'Bills', date: DateTime(y, m, 7), type: 'expense'),
    Transaction(title: 'Udemy Course - Flutter', amount: 12.99, category: 'Education', date: DateTime(y, m, 8), type: 'expense'),
    Transaction(title: 'Dinner at Olive Garden', amount: 48.75, category: 'Food', date: DateTime(y, m, 8), type: 'expense'),
    Transaction(title: 'Spotify Premium', amount: 9.99, category: 'Entertainment', date: DateTime(y, m, 9), type: 'expense'),
    Transaction(title: 'Target - Household', amount: 34.20, category: 'Shopping', date: DateTime(y, m, 9), type: 'expense'),
    Transaction(title: 'Phone Bill', amount: 55.00, category: 'Bills', date: DateTime(y, m, 10), type: 'expense'),
    Transaction(title: 'Pharmacy - Vitamins', amount: 22.50, category: 'Health', date: DateTime(y, m, 10), type: 'expense'),
    Transaction(title: 'DoorDash Pizza Night', amount: 31.40, category: 'Food', date: DateTime(y, m, 11), type: 'expense'),
    Transaction(title: 'Parking Downtown', amount: 8.00, category: 'Transport', date: DateTime(y, m, 12), type: 'expense'),
    Transaction(title: 'Movie Tickets', amount: 28.00, category: 'Entertainment', date: DateTime(y, m, 12), type: 'expense'),
    Transaction(title: 'Weekly Groceries', amount: 93.15, category: 'Food', date: DateTime(y, m, 13), type: 'expense'),
    Transaction(title: 'Dentist Checkup', amount: 75.00, category: 'Health', date: DateTime(y, m, 14), type: 'expense'),
    Transaction(title: 'Bookstore Purchase', amount: 18.99, category: 'Education', date: DateTime(y, m, 14), type: 'expense'),
    Transaction(title: 'Lyft to Airport', amount: 42.00, category: 'Transport', date: DateTime(y, m, 15), type: 'expense'),
    Transaction(title: 'Rent Payment', amount: 1450.00, category: 'Bills', date: DateTime(y, m, 1), type: 'expense', note: 'Monthly rent'),
    Transaction(title: 'Side hustle payout', amount: 320.00, category: 'Income', date: DateTime(y, m, 15), type: 'income'),
    Transaction(title: 'Coffee Beans - Amazon', amount: 14.50, category: 'Food', date: DateTime(y, m, 16), type: 'expense'),
    Transaction(title: 'Car Insurance', amount: 128.00, category: 'Bills', date: DateTime(y, m, 16), type: 'expense'),
  ];
}
