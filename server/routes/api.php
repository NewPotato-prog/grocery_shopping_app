<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\UserController;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\ProductController;
use App\Http\Controllers\CategoryController;
use App\Http\Controllers\SellerController;

/* User Routes */

// Body should contain "token"
// Will authenticate using token and return the user
Route::get('/user', [UserController::class ,'show'])->middleware('auth:sanctum');

Route::post('/user', [UserController::class, 'store']); // Internal function, would be used in AuthController

Route::put('/user',[UserController::class, 'update'])->middleware('auth:sanctum');

Route::delete('/user', [UserController::class, 'destroy'])->middleware('auth:sanctum');

// Get and Add Orders, deleting order doesn't make sense...
Route::get('/user/orders', [UserController::class, 'showOrders'])->middleware('auth:sanctum');

Route::post('/user/orders', [UserController::class, 'storeOrder'])->middleware('auth:sanctum');

//Get, Add and Delete Items from favorites
Route::get('/user/favorites', [UserController::class, 'showFavorites'])->middleware('auth:sanctum');

Route::post('/user/favorites', [UserController::class, 'storeFavorites'])->middleware('auth:sanctum');

Route::delete('/user/favorites', [UserController::class, 'destroyFavorites'])->middleware('auth:sanctum');

/* Seller Routes */
// Should Protect it, only signed in users and sellers should be able to access their info
// For modifying, only the Seller and maybe admin should have control, which I haven't made yet
Route::get('sellers/{id}', [SellerController::class, 'show']);

/* Products routes */

Route::resource('/categories', CategoryController::class);

Route::get('/products/{id}', [ProductController::class, 'show']);

Route::get('/products/q/{query}', [ProductController::class, 'query']);

Route::get('/products/cat/{id}', [ProductController::class, 'category']);

/* Auth Routes */

// Get route for existing user and post route for new User
Route::get('/auth/existing', [AuthController::class, 'getExistingUserOtp']);

Route::post('/auth/new', [AuthController::class, 'getNewUserOtp']);

// Verify will have same route, it'll create a new user if it doesn't exists
Route::post('/auth/verify', [AuthController::class, 'verify']); 

/* Testing route 
 ! SHOULD NOT BE IN PRODUCTION AT ALL!
 */
Route::get('/auth/token/{id}', [AuthController::class, 'getToken']);