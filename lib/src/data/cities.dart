/// Major Pakistani cities. Pakistan uses UTC+5 all year (no daylight saving).
library;

class City {
  const City(this.name, this.province, this.latitude, this.longitude);

  final String name;
  final String province;
  final double latitude;
  final double longitude;
}

const pakistanUtcOffset = Duration(hours: 5);

const cities = <City>[
  City('Karachi', 'Sindh', 24.8607, 67.0011),
  City('Lahore', 'Punjab', 31.5204, 74.3587),
  City('Faisalabad', 'Punjab', 31.4504, 73.1350),
  City('Rawalpindi', 'Punjab', 33.5651, 73.0169),
  City('Islamabad', 'Islamabad Capital Territory', 33.6844, 73.0479),
  City('Multan', 'Punjab', 30.1575, 71.5249),
  City('Gujranwala', 'Punjab', 32.1877, 74.1945),
  City('Sialkot', 'Punjab', 32.4945, 74.5229),
  City('Sargodha', 'Punjab', 32.0740, 72.6861),
  City('Bahawalpur', 'Punjab', 29.3956, 71.6836),
  City('Sahiwal', 'Punjab', 30.6682, 73.1114),
  City('Jhang', 'Punjab', 31.2781, 72.3317),
  City('Rahim Yar Khan', 'Punjab', 28.4202, 70.2952),
  City('Hyderabad', 'Sindh', 25.3960, 68.3578),
  City('Sukkur', 'Sindh', 27.7052, 68.8574),
  City('Peshawar', 'Khyber Pakhtunkhwa', 34.0151, 71.5249),
  City('Mardan', 'Khyber Pakhtunkhwa', 34.1986, 72.0404),
  City('Abbottabad', 'Khyber Pakhtunkhwa', 34.1688, 73.2215),
  City('Quetta', 'Balochistan', 30.1798, 66.9750),
  City('Gwadar', 'Balochistan', 25.1264, 62.3225),
  City('Gilgit', 'Gilgit-Baltistan', 35.9208, 74.3080),
  City('Muzaffarabad', 'Azad Kashmir', 34.3700, 73.4711),
];
