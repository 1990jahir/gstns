import 'package:flutter/material.dart';

class BankAccountModel {
  final int slNo;
  final String bankName;
  final String accountNo;
  final String ifsc;
  final String branch;
  final String balance;
  final String accountType;
  final List<Color> cardGradient;

  const BankAccountModel({
    required this.slNo,
    required this.bankName,
    required this.accountNo,
    required this.ifsc,
    required this.branch,
    required this.balance,
    required this.accountType,
    required this.cardGradient,
  });
}

/// Model representing a Bank Transaction matching the GSTSOF web table columns:
/// SL. No, Action, Date, Account Name, Type, Ref / Cheque No., Party, Debit (Dr), Credit (Cr), Balance, Status
class BankTransactionModel {
  final int slNo;
  final String title;
  final String accountName;
  final String mode;
  final String date;
  final String ref;
  final String party;
  final String amount;
  final String balance;
  final bool isCredit;
  final String status;

  const BankTransactionModel({
    required this.slNo,
    required this.title,
    required this.accountName,
    required this.mode,
    required this.date,
    required this.ref,
    required this.party,
    required this.amount,
    required this.balance,
    required this.isCredit,
    required this.status,
  });
}

/// Expense Item Model matching exact fields from GSTSOF web table:
/// SL. No, Date, EXP No., Party, Payment, Amount, Due Date, Action
class ExpenseModel {
  final int slNo;
  final String expNo;
  final String date;
  final String party;
  final String paymentMode;
  final String amount;
  final String dueDate;
  final String category;
  final bool gstClaimable;

  const ExpenseModel({
    required this.slNo,
    required this.expNo,
    required this.date,
    required this.party,
    required this.paymentMode,
    required this.amount,
    required this.dueDate,
    required this.category,
    this.gstClaimable = false,
  });
}

/// Expense Category Model matching exact fields from GSTSOF web table:
/// SL. No, Category Name, Description, Status, Action
class ExpenseCategoryModel {
  final int slNo;
  final String name;
  final String description;
  final String status;
  final bool isActive;

  const ExpenseCategoryModel({
    required this.slNo,
    required this.name,
    required this.description,
    required this.status,
    this.isActive = true,
  });
}
