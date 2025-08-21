<?php

namespace App\Http\Controllers;

use App\Models\Product;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

class ProductController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index(): Response
    {
        //
        try {
            return response(content: Product::all(),status: 200);
        } catch (\Throwable $th) {
            return response(content: $th, status: 400);
        }
    }

    public function show(string $id): Response
    {
        try {
            if($id === '') return $this->index();
            $prod = Product::findOrFail($id);
            return response(content: $prod, status: 200);
        } catch (\Throwable $th) {
            return response(content: $th, status: 404);
        }
    }

    /**
     * Display the specified resource.
     */
    public function store(Request $request): Response
    {
        try {
            return response(content: Product::create($request->all()), status: 200);
        } catch (\Throwable $th) {
            return response(content: $th, status: 400);
        }
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id): Response
    {
        try {
            $product = Product::where(column: 'id', operator: $id)->update( $request->all());
            return response(content: $product, status: 201);
        } catch (\Throwable $th) {
            return response(content: $th, status: 400);
        }
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id): Response
    {
        try {
            $deleted = Product::where(column: 'id', operator: $id )->delete();
            return response(content: $deleted, status: 201);
        } catch (\Throwable $th) {
            return response(content: $th, status: 400);
        }
    }

    public function query(string $query) {
        try {
            $product = Product::whereLike('name', "%$query%")->get();
            return response($product,200);
        } catch (\Throwable $th) {
            return response($th,400);
        }
    }
    public function category(string $id) {
        try {
            if ($id === 'all') return $this->index();
            $product = Product::where('cat_id', '=',$id)->get();
            return response($product,200);
        } catch (\Throwable $th) {
            return response($th,400);
        }
    }
}
