<?php

namespace Tests\Feature;

use Tests\TestCase;

class ExampleTest extends TestCase
{
    public function test_public_homepage_loads(): void
    {
        $this->get('/')->assertOk();
    }
}
