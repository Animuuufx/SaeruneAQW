@extends('layouts.app')
@section('title', 'Play')
@section('content')
<section class="page-heading">
    <div class="eyebrow">ENTER THE REALM</div>
    <h1>Play <em>Saerune.</em></h1>
    <p>Launch the Saerune Flash loader directly in your browser.</p>
</section>

@php
    $loaderFile = public_path('gamefiles/loader_v0.0.12_1798253181.swf');
    $loaderUrl = asset('gamefiles/loader_v0.0.12_1798253181.swf').'?v='.(is_file($loaderFile) ? filemtime($loaderFile) : '1');
@endphp

<section class="play-launch">
    <div class="play-launch-bar">
        <div>
            <span class="panel-kicker">GAME CLIENT</span>
            <strong>Saerune Loader</strong>
        </div>
        <span class="flash-plugin-label">Requires Adobe Flash Player</span>
    </div>

    <div class="flash-stage">
        <object
            class="saerune-flash"
            type="application/x-shockwave-flash"
            data="{{ $loaderUrl }}"
            width="9600"
            height="5500"
            aria-label="Saerune game loader"
        >
            <param name="movie" value="{{ $loaderUrl }}">
            <param name="quality" value="high">
            <param name="bgcolor" value="#000000">
            <param name="allowScriptAccess" value="sameDomain">
            <param name="allowFullScreen" value="true">
            <param name="allowNetworking" value="all">
            <param name="wmode" value="direct">
            <embed
                src="{{ $loaderUrl }}"
                type="application/x-shockwave-flash"
                width="9600"
                height="5500"
                quality="high"
                bgcolor="#000000"
                allowscriptaccess="sameDomain"
                allowfullscreen="true"
                allownetworking="all"
                wmode="direct"
            >
        </object>
    </div>

    <div class="play-launch-footer">
        <span>Loader file: <code>gamefiles/Loader4.swf</code></span>
        <span>Game API: <code>/api/data/gameversion</code></span>
    </div>
</section>
@endsection
