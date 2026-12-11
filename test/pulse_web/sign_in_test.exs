defmodule PulseWeb.SignInTest do
  @moduledoc """
  Сквозной сценарий: вход через форму, доступ к рабочей области, выход.
  """
  use PulseWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  describe "вход" do
    test "форма входа отображается", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/sign-in")

      assert html =~ "user[email]"
      assert html =~ "user[password]"
    end

    test "вход по короткому логину открывает рабочую область", %{conn: conn} do
      Pulse.Factory.create_user(%{email: "admin", password: "admin"})
      {:ok, view, _html} = live(conn, ~p"/sign-in")

      response =
        view
        |> form("form", user: %{email: "admin", password: "admin"})
        |> submit_form(conn)

      assert redirected_to(response) == "/"
      assert {:ok, _, _} = live(recycle(response), ~p"/")
    end
  end
end
