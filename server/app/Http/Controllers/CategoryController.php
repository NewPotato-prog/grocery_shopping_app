<?php

namespace App\Http\Controllers;

use App\Models\Category;

class CategoryController extends Controller
{
    public function index()
    {
        //
        try {
            //code...
            return response(Category::all(), 200);
        } catch (\Throwable $th) {
            //throw $th;
            return response($th, 400);
        }
    }

    public function show(string $id)
    {
        //
        try {
            //code...
            return response(Category::findOrFail($id), 200);
        } catch (\Throwable $th) {
            //throw $th;
            return response($th, 400);
        }
    }
} 
