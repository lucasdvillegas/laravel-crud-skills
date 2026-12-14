<?php

namespace App\Http\Controllers;

use App\Http\Requests\__MODEL__Request;
use App\Models\__MODEL__;
use Illuminate\Database\QueryException;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

class __MODEL__Controller extends Controller
{
    public function index(Request $request): Response
    {
        $search = trim((string) $request->string('search'));
        $perPage = (int) $request->integer('per_page', __DEFAULT_PER_PAGE__);
        $perPage = in_array($perPage, __PER_PAGE_VALUES__, true) ? $perPage : __DEFAULT_PER_PAGE__;

        $__MODEL_PLURAL__ = __MODEL__::query()
__EAGER_LOAD__
__SEARCH_BLOCK__
            ->latest()
            ->paginate($perPage)
            ->withQueryString();

        return Inertia::render('__MODEL__/Index', [
            '__MODEL_PLURAL__' => $__MODEL_PLURAL__,
            'filters' => [
                'search' => $search,
            ],
        ]);
    }

    public function create(): Response
    {
        return __CREATE_INERTIA_RENDER__;
    }

    public function store(__MODEL__Request $request): RedirectResponse
    {
        __MODEL__::create($request->validated());

        return redirect()->route('__ROUTE_NAME__.index');
    }

    public function edit(__MODEL__ $__MODEL_CAMEL__): Response
    {
        return Inertia::render('__MODEL__/Update', [
            '__MODEL_CAMEL__' => $__MODEL_CAMEL__,
__EDIT_INERTIA_PROPS__
        ]);
    }

    public function update(__MODEL__Request $request, __MODEL__ $__MODEL_CAMEL__): RedirectResponse
    {
        $__MODEL_CAMEL__->update($request->validated());

        return redirect()->route('__ROUTE_NAME__.index');
    }

    public function destroy(__MODEL__ $__MODEL_CAMEL__): RedirectResponse
    {
        try {
            $__MODEL_CAMEL__->delete();
        } catch (QueryException) {
            return back()->withErrors([
                'error' => 'No se puede eliminar porque tiene registros relacionados.',
            ]);
        }

        return redirect()->route('__ROUTE_NAME__.index');
    }
}
