
defmodule ElixirTodoListWeb.TodoLive do
  use ElixirTodoListWeb, :live_view

  alias ElixirTodoList.Repo
  alias ElixirTodoList.Task

  # Carrega as tarefas do SQLite
  @impl true
  def mount(_params, _session, socket) do
    tasks = Repo.all(Task)
    changeset = Task.changeset(%Task{}, %{})

    socket =
      assign(socket,
        tasks: tasks,
        form: to_form(changeset)
      )

    {:ok, socket}
  end

  # Cadastra novas tarefas
  @impl true
  def handle_event("save_task", %{"task" => task_params}, socket) do
    changeset = Task.changeset(%Task{}, task_params)

    updated_socket =
      case Repo.insert(changeset) do
        {:ok, _new_task} ->
          empty_changeset = Task.changeset(%Task{}, %{})

          socket
          |> assign(:tasks, Repo.all(Task))
          |> assign(:form, to_form(empty_changeset))
          |> put_flash(:info, "Tarefa salva com sucesso!")

        {:error, failed_changeset} ->
          assign(socket, form: to_form(failed_changeset))
      end

    {:noreply, updated_socket}
  end

  # Exclui uma tarefa permanentemente
  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    task = Repo.get(Task, id)

    if task do
      Repo.delete(task)
    end

    socket =
      socket
      |> assign(:tasks, Repo.all(Task))
      |> put_flash(:info, "Tarefa removida com sucesso!")

    {:noreply, socket}
  end

  # Marca ou desmarca a conclusao
  @impl true
  def handle_event(
        "toggle_complete",
        %{"id" => id, "task" => task_params},
        socket
      ) do
    task = Repo.get!(Task, id)

    completed_status = task_params["completed"] == "true"

    changeset =
      Task.changeset(task, %{completed: completed_status})

    Repo.update(changeset)

    socket =
      assign(socket, tasks: Repo.all(Task))

    {:noreply, socket}
  end

  # Interface com Tailwind CSS e daisyUI
  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="w-full max-w-lg mx-auto mt-12 p-6 bg-white rounded-xl shadow-lg border border-gray-100">

        <h1 class="text-3xl font-bold mb-2 text-center text-gray-800">
          Minha Lista de Tarefas
        </h1>

        <p class="text-center text-gray-500 mb-8">
          Gerenciamento de tarefas com Elixir e Phoenix LiveView
        </p>

        <%!-- Formulario para novas tarefas --%>
        <.form for={@form} id="task-form" phx-submit="save_task">
          <.input
            field={@form[:title]}
            type="text"
            label="Nova Tarefa"
            placeholder="O que precisa ser feito?"
          />

          <div class="mt-4">
            <.button variant="primary" phx-disable-with="Salvando...">
              Adicionar Tarefa
            </.button>
          </div>
        </.form>

        <%!-- Lista de tarefas cadastradas --%>
        <div class="mt-8">
          <h2 class="text-lg font-semibold text-gray-700 mb-3">
            Tarefas cadastradas
          </h2>

          <p :if={Enum.empty?(@tasks)} class="text-gray-400 text-center py-6">
            Nenhuma tarefa cadastrada.
          </p>

          <ul id="task-list">
            <li
              :for={task <- @tasks}
              id={"task-#{task.id}"}
              class="flex justify-between items-center gap-3 p-3 border-b border-gray-200"
            >
              <% task_form =
                Task.changeset(task, %{})
                |> to_form(id: "task-#{task.id}") %>

              <%!-- Checkbox individual --%>
              <.form
                for={task_form}
                phx-change="toggle_complete"
                phx-value-id={task.id}
                class="flex-grow min-w-0"
              >
                <div class="flex items-center gap-4">
                  <.input
                    type="checkbox"
                    field={task_form[:completed]}
                    class="flex-shrink-0"
                  />

                  <label class={
                    if task.completed,
                      do: "line-through text-gray-400 italic",
                      else: "text-gray-900 font-medium"
                  }>
                    {task.title}
                  </label>
                </div>
              </.form>

              <%!-- Botao excluir --%>
              <.button
                type="button"
                phx-click="delete"
                phx-value-id={task.id}
                class="!p-1 !bg-red-500 hover:!bg-red-700 text-white font-bold rounded-full"
              >
                &times;
              </.button>
            </li>
          </ul>
        </div>

        <div class="mt-8 text-center text-xs text-gray-400">
          Elixir • Phoenix LiveView • SQLite
        </div>
      </div>
    </Layouts.app>
    """
  end
end
