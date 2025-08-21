<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Twilio\Rest\Client;
use Illuminate\Support\Facades\Http;

class AuthController extends Controller
{
 /*
 IDK how class variables work in php T_T

 private $twilioService= self::$twilio->verify->v2

                ->services("VA3a7f235e540a5efdaf23e6a122deb8f7");
 */

    public function getExistingUserOtp(Request $request) {
        try {
            $dbPhone = $request->get("phone");
            $user = User::where('phone', '=',$dbPhone )->first();

            if($user == null) return response(['message' => 'User Not found!'], 400);

            $twilioSid = "TwilioAccountSid";
            $twilioToken = "TwilioUserToken";

            $phone = str_replace(' ', '', $request->get('phone')) ;

            $twilio =  new Client($twilioSid, $twilioToken);

            $verification = $twilio->verify->v2

                ->services("TwilioServiceTokenGoesHere")
                ->verifications->create( 
                    $phone,
                    "sms"
                );
            
            return response($verification->status, 200);
        } catch (\Throwable $th) {
            return response($th, 400);
        }
    }
    public function getNewUserOtp(Request $request) {
        try {
            $dbPhone = $request->get("phone");
            $user = User::where('phone', '=',$dbPhone )->first();
            if($user != null) return response(['message' => 'User Already Exists!'], 400);

            $twilioSid = "TwilioAccountSid";
            $twilioToken = "TwilioUserToken";
            $phone = str_replace(' ', '', $request->get('phone')) ;
            $twilio =  new Client($twilioSid, $twilioToken);
            $verification = $twilio->verify->v2

                ->services("TwilioServiceTokenGoesHere")
                ->verifications->create( 
                    $phone,
                    "sms"
                );
            
            return response($verification->status, 200);
        } catch (\Throwable $th) {
            return response($th, 400);
        }
    }

    public function verify(Request $request) {

        try {
            $dbPhone = $request->get("phone");
            $phone =  str_replace(' ', '',$dbPhone);

             // Check If user Already exists
            $user = User::where('phone', '=',$dbPhone )->first();

            // If don't add it to database first
            if(!$user) {
                try {
                    // If user is not found, it's probably a request to add new one,
                    // If so, check email ( since phone is already non-existent ), can't have duplicate emails...
                    $checkEmail = User::where('email', '=',$request->get('email'))->first();
                    if($checkEmail != null) return response(['message' => 'Email already exists!'], 400);
                    
                    $res = Http::post('http://localhost/grocery/api/user', $request);
                    $user = $res->json()->user;

                   /*  if($user == null) {
                        throw new Exception('Error while creating User ');
                    } */
                } catch (\Throwable $th) {
                    //throw $th;
                    return response(["Response While Creating New User " => $res, 'User' => $user, 'Request' => $request,"Error" => $th ], 500);
                }
            }

            $twilioSid = "TwilioAccountSid";
            $twilioToken = "TwilioUserToken";
            $twilio =  new Client($twilioSid, $twilioToken);
            $verify = $twilio->verify->v2

                ->services("TwilioServiceTokenGoesHere")

                ->verificationChecks->create([

                    "to" => $phone,

                    "code" => $request->get('code'),

                ]
            );
            if (!$verify->valid) return response(['message' => 'Invalid OTP'], 401);

            $userToken = $user->createToken($user->name)->plainTextToken;
            return response(["status" => $verify->status, "token" => $userToken], 200);

        } catch (\Throwable $th) {
            //throw $th
            error_log($th->getMessage());
            return response($th,  500);
        }
    }

    public function getToken($id){
        $token = User::findOrFail($id)->createToken('testToken');
        return response(['token' =>$token->plainTextToken]);
    }
}
