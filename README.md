# grocery_shopping_app

A basic shopping app made in Flutter and API in Laravel php framework

### Features

- Login/Sign-up using OTP verification (requires Twilio account to set up )
- Cart Items and User is stored locally using Isar DB
- Products and Categories comes from API ( easy to add more later on )
- Ability to search through products
- Mark/Un-mark Products as favorite
- Dynamic Cart Items (updates in real time)

## How to use

### NOTE : You must have php and flutter-sdk set up on your development machine

- First clone this repo

`git clone https://github.com/NewPotato-prog/grocery_shopping_app.git`

- Start Laravel Server

`cd server && php artisan serve`

- Once the server has started, open up another terminal in project directory and run

  `flutter run`

  This will launch the app for your default platform in debug mode, and should work as expected.

## Bugs

- The Orders page will only show loading indicator, this is due to how sqlite has managed the json data stored in orders, I haven't fixed it as it is irrelevant to the layout I was given. but if you have mariadb/MySQL set up you can use `server/grocery.sql` to copy the database on your local server, also edit the `server/.env` file to switch to your preferred Database.
- The otp verification will not work as it requires an twilio account and it's keys, you can place your keys in `server/HTTP\Controllers/AuthController.php` file at relevant places to use Login/Sign-up functionality.

## Screenshots

<img src='/screenshots/1.png' width='50%' height='50%'>
<img src='/screenshots/2.png' width='50%' height='50%'>
<img src='/screenshots/3.png' width='50%' height='50%'>
<img src='/screenshots/4.png' width='50%' height='50%'>
