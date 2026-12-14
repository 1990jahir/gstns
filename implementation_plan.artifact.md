# Implementation Plan: Invoices Page Revamp & Search Filter Bottom Sheet

This plan outlines the professional revamp of the **Invoices Page** (`InvoicesPage`), moving the search bar into an AppBar search icon that opens an advanced filter bottom sheet, adding a Floating Action Button (`FAB`) for creating invoices/customers, and redesigning filter bottom sheets for both Invoices and Customers.

## User Review Required

> [!IMPORTANT]
> **Invoices Page Revamp & Filter Bottom Sheet**:
> 1. **AppBar Search Icon**: Replaces the permanent search bar with a clean action bar search icon triggering a filter bottom sheet.
> 2. **Floating Action Button (FAB)**: Prominent `+ Create Invoice` / `+ Create Customer` floating action button.
> 3. **Redesigned Bottom Sheets**: Modern bottom sheets with clean filter pills, date ranges, and status selectors.
> 4. **Revamped Invoices UI**: Sleeker card layout with status badges, tax breakdowns, and action menus.

## Proposed Changes

### 1. Invoices & Customer Modules (`lib/features/invoice/` & `customer/`)
- **[MODIFY] [invoices_page.dart](file:///D:/Flutter%20BackUp/new_code/lib/features/invoice/presentation/pages/invoices_page.dart)**: Revamp UI, remove top search bar, add search icon action triggering filter bottom sheet, and add FAB for creating invoices.
- **[MODIFY] [customers_page.dart](file:///D:/Flutter%20BackUp/new_code/lib/features/customer/presentation/pages/customers_page.dart)**: Add redigned filter bottom sheet and ensure FAB for creating customers.

## Verification Plan

### Automated Tests
- Run `flutter test` to ensure tests pass.
- Run `flutter analyze` to verify zero static analysis errors or warnings.

### Manual Verification
- Test search action bar icon opening the filter bottom sheet.
- Test FAB for creating invoices/customers.
