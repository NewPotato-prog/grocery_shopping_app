<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use App\Models\Order;
use App\Models\Favorite;
use Exception;

class UserController extends Controller
{
    /* *
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        //
        try {
            $name = $request->get('name');
            $email = $request->get('email');
            $phone = $request->get('phone');

        if (!$name || !$email || !$phone) {
            throw new Exception('Insufficient data provided', 400);
        }

            $User = new User();
            $User->name = $name;
            $User->email = $email;
            $User->phone = $phone;

            $User->save();
            return response(["user" =>$User], 201);


        } catch (\Throwable $th) {
            return response($th, 400);
        }
    }

    /*
     * Display the specified resource.
    */
    public function show(Request $request)
    {
        // Get user by Id
        try {

            return response($request->user(), 200);
        } catch (\Throwable $th) {
            //throw $th;
            print('Error Occurred');
            return response($th, 400);
        }
    }

    /* 
    * Test Function
    */
    public function getUserByMobile(String $mob) {
        try {
            $user = User::where('phone', '=', $mob)->first();
            if ($user == null) return response(['message' => 'failed to find user', 'mob' => $mob], 400);
            response(['user' => json_encode($user)], 200);
        } catch (\Throwable $th) {
            //throw $th;
            response($th,500);
        }
    }

    /*
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Request $request)
    {
        //
        try {
            $uid = $request->user()->id;
            $deleted = User::destroy($uid);
            if(!$deleted) {
                return response(['message' => 'Failed to delete user', 'Request' => $request ], 400);
            }
            // ! Delete all favorites as well -> Foreign key would take care of that
            // Favorite::where('uid', '=',$uid)->delete();
            return response(['message' => 'User Removed From Database'], 200);
        } catch (\Throwable $th) {
            //throw $th;
            return response(['message' => 'Error Occurred while Deleting User', 'Request' => $request, 'Error' => $th], 500);
        }
    }

    public function showOrders(Request $request)
    {
        // Show Orders for user
        $uid = $request->user()->id;
        try {
            $orders = Order::where('uid','=', $uid)->get();
            return response($orders, 200);
        } catch (\Throwable $th) {
            print('Error Occurred when getting orders');
            return response($th, 404);
        }
    }
     public function storeOrder(Request $request)
    {
        //
        try {
            $uid = $request->user()->id;
            $items = $request->input('items');

            if ($uid == '' || $items == '') {
                throw new Exception('Insufficient Data provided');
            }

            $orderInst = new Order();
            $orderInst->status = 'In process';
            $orderInst->uid = $uid;
            $orderInst->items = json_encode( $items);


            $orderInst->save();

            return response($orderInst, 201);
        } catch (\Throwable $th) {
            print("Error Occurred while adding new order to db");
            return response($th, 400);
        }
    }
     public function storeFavorites(Request $request)
    {
        //
        try {
            $uid = $request->user()->id;
            $pid = $request->input('pid');
            if ($uid === '' || $pid === '') {
                return response(["message" => "Insufficient data provided"], 400);
            }

            // Check if favorites already exists
            $fav = Favorite::where('uid', '=', $uid, 'and')->where('pid','=',$pid);
            $favExists = $fav->first();

            // If exists, just return
            if ( $favExists != null) {
                return response(['message' => 'Already in favorites!'], 200);
            }

            $favInst = new Favorite();
            $favInst->uid = $uid;
            $favInst->pid = $pid;
            $favInst->save();

            return response($favInst, 201);
        } catch (\Throwable $th) {
            print("Error Occurred while adding new fav to db");
            return response($th, 500);
        }
    }

    public function destroyFavorites(Request $request){
        try {
            //code...
             $uid = $request->user()->id;
            $pid = $request->input('pid');
            if ($uid === '' || $pid === '') {
                return response(["message" => "Insufficient data provided"], 400);
            }

            $fav = Favorite::where('uid', '=', $uid, 'and')->where('pid','=',$pid);
            $favExists = $fav->first();

            // If doesn't exists, just return
            if ( $favExists == null) {
                return response(['message' => 'Not in favorites!'], 200);
            }

            $fav->delete();
            return response(['message' => 'Item removed from favorites'], 200);

        } catch (\Throwable $th) {
            //throw $th;
            return response(['message' => 'Some error Occurred', 'Error' => $th], 500);
        }
    }

     public function showFavorites(Request $request)
    {
        // Show favorites for user
        $uid = $request->user()->id;
        try {
            $favs = Favorite::where('uid','=', $uid)->get();
            return response($favs, 200);
        } catch (\Throwable $th) {
            print('Error Occurred when getting favs');
            return response($th, 404);
        }
    }
}
