/// Currency codes the backend stores (`LKR`) with the web labels.
/// Shared by registration and General Settings.
const generalCurrencies = {
  'LKR': 'LKR (Rs.)',
  'USD': r'USD ($)',
  'EUR': 'EUR (€)',
  'GBP': 'GBP (£)',
};

/// Time zones the backend stores (`Asia/Colombo`) with the web labels.
const generalTimeZones = {
  'Asia/Colombo': 'Asia/Colombo (GMT+5:30)',
  'Asia/Dubai': 'Asia/Dubai (GMT+4:00)',
  'Asia/Singapore': 'Asia/Singapore (GMT+8:00)',
  'UTC': 'UTC (GMT+0:00)',
};

/// The web saves the label ("LKR (Rs.)"), the live server has the code
/// ("LKR"): both become the code.
String settingCode(String v) => v.trim().split(' ').first;
