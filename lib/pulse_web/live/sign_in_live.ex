defmodule PulseWeb.SignInLive do
  use PulseWeb, :live_view

  def render(assigns) do
    ~H"""
    <main class="mx-auto max-w-md px-6 py-16">
      <p class="font-semibold">Qinalma ERP</p>
      <h1 class="my-6 text-3xl font-bold">Вход в рабочую область</h1>
      <p :if={message = Phoenix.Flash.get(@flash, :error)} role="alert">{message}</p>
      <.form for={%{}} action="/auth/user/password/sign_in" class="grid gap-4">
        <.input
          name="user[email]"
          id="login"
          value=""
          label="Логин или email"
          autocomplete="username"
          required
        />
        <.input
          name="user[password]"
          id="password"
          value=""
          type="password"
          label="Пароль"
          autocomplete="current-password"
          required
        />
        <button class="rounded bg-slate-900 px-4 py-2 text-white">Войти</button>
      </.form>
      <nav class="mt-5 flex gap-4">
        <a href="/reset">Забыли пароль?</a><a href="/register">Регистрация</a>
      </nav>
    </main>
    """
  end
end
