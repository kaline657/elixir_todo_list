
defmodule ElixirTodoListWeb.TodoLive do
  use ElixirTodoListWeb, :live_view

  alias ElixirTodoList.Repo
  alias ElixirTodoList.Task

  # Carrega as tarefas do banco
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

  # Cadastra uma nova tarefa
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

  # Exclui uma tarefa do banco de dados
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

  # Interface da aplicacao
  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="w-full max-w-lg mx-auto mt-12 p-6 bg-white rounded-lg shadow-md">
        <h1 class="text-3xl font-bold mb-6 text-center text-gray-800">
          Minha Lista de Tarefas (com DB!)
        </h1>

        <%!-- Formulario de cadastro --%>
        <.form for={@form} id="task-form" phx-submit="save_task">
          <.input
            field={@form[:title]}
            type="text"
            label="Nova Tarefa"
            placeholder="O que precisa ser feito?"
          />

          <.button variant="primary" phx-disable-with="Salvando...">
            Adicionar Tarefa
          </.button>
        </.form>

        <%!-- Lista de tarefas --%>
        <div class="mt-8">
          <ul id="task-list">
            <li
              :for={task <- @tasks}
              class="flex justify-between items-center p-3 border-b"
            >
              <span class={
                if task.completed,
                  do: "line-through text-gray-500",
                  else: "text-gray-900"
              }>
                {task.title}
              </span>

              <%!-- Botao vermelho para excluir --%>
              <.button
                type="button"
                phx-click="delete"
                phx-value-id={task.id}
                class="!p-2 !bg-red-600 hover:!bg-red-700 text-white font-bold rounded-full"
              >
                &times;
              </.button>
            </li>
          </ul>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
