
defmodule ElixirTodoListWeb.TodoLive do
  use ElixirTodoListWeb, :live_view

  alias ElixirTodoList.Repo
  alias ElixirTodoList.Task

  # Carrega as tarefas salvas no banco
  @impl true
  def mount(_params, _session, socket) do
    tasks = Repo.all(Task)
    changeset = Task.changeset(%Task{}, %{})

    {:ok,
     assign(socket,
       tasks: tasks,
       form: to_form(changeset)
     )}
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
          |> put_flash(:info, "Tarefa adicionada com sucesso!")

        {:error, failed_changeset} ->
          assign(socket, form: to_form(failed_changeset))
      end

    {:noreply, updated_socket}
  end

  # Exclui uma tarefa do SQLite
  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    task = Repo.get(Task, id)

    if task do
      Repo.delete(task)
    end

    socket =
      socket
      |> assign(:tasks, Repo.all(Task))
      |> put_flash(:info, "Tarefa excluida com sucesso!")

    {:noreply, socket}
  end

  # Marca ou desmarca uma tarefa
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

    {:noreply, assign(socket, tasks: Repo.all(Task))}
  end

  # Interface principal
  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <%!-- Apresentacao --%>
      <section class="overflow-hidden rounded-3xl bg-gradient-to-r from-indigo-700 via-violet-700 to-purple-700 p-7 text-white shadow-lg sm:p-10">
        <div class="flex items-center justify-between gap-5">
          <div>
            <span class="rounded-full bg-white/15 px-3 py-1 text-xs font-semibold">
              MEU PLANEJAMENTO
            </span>

            <h1 class="mt-5 text-3xl font-bold tracking-tight sm:text-4xl">
              Organize suas tarefas.
            </h1>

            <p class="mt-3 max-w-lg text-sm leading-6 text-indigo-100 sm:text-base">
              Um espaço simples para planejar suas atividades,
              acompanhar seu progresso e manter tudo em ordem.
            </p>
          </div>

          <div class="hidden shrink-0 rounded-3xl bg-white/15 p-5 sm:block">
            <.icon name="hero-clipboard-document-check" class="size-12 text-white" />
          </div>
        </div>
      </section>

      <%!-- Indicadores --%>
      <section class="mt-6 grid grid-cols-1 gap-4 sm:grid-cols-3">
        <div class="rounded-2xl border border-slate-200 bg-white p-5 shadow-sm">
          <p class="text-sm font-medium text-slate-500">Total de tarefas</p>
          <p class="mt-2 text-3xl font-bold text-slate-900">
            {length(@tasks)}
          </p>
        </div>

        <div class="rounded-2xl border border-slate-200 bg-white p-5 shadow-sm">
          <p class="text-sm font-medium text-slate-500">Pendentes</p>
          <p class="mt-2 text-3xl font-bold text-amber-600">
            {Enum.count(@tasks, fn task -> not task.completed end)}
          </p>
        </div>

        <div class="rounded-2xl border border-slate-200 bg-white p-5 shadow-sm">
          <p class="text-sm font-medium text-slate-500">Concluídas</p>
          <p class="mt-2 text-3xl font-bold text-emerald-600">
            {Enum.count(@tasks, fn task -> task.completed end)}
          </p>
        </div>
      </section>

      <%!-- Cadastro de tarefas --%>
      <section class="mt-6 rounded-3xl border border-slate-200 bg-white p-6 shadow-sm sm:p-8">
        <div class="mb-6">
          <h2 class="text-xl font-bold text-slate-900">
            Nova tarefa
          </h2>
          <p class="mt-1 text-sm text-slate-500">
            Adicione uma atividade à sua lista.
          </p>
        </div>

        <.form for={@form} id="task-form" phx-submit="save_task">
          <.input
            field={@form[:title]}
            type="text"
            label="O que você precisa fazer?"
            placeholder="Ex.: Estudar programação funcional"
            class="input w-full !h-12"
          />

          <div class="mt-5">
            <.button
              variant="primary"
              phx-disable-with="Salvando..."
              class="!border-indigo-600 !bg-indigo-600 hover:!bg-indigo-700 !text-white !rounded-xl !px-6"
            >
              + Adicionar tarefa
            </.button>
          </div>
        </.form>
      </section>

      <%!-- Lista de tarefas --%>
      <section class="mt-6 rounded-3xl border border-slate-200 bg-white p-6 shadow-sm sm:p-8">
        <div class="mb-6 flex flex-wrap items-center justify-between gap-3">
          <div>
            <h2 class="text-xl font-bold text-slate-900">
              Minhas tarefas
            </h2>

            <p class="mt-1 text-sm text-slate-500">
              Marque as atividades conforme forem concluídas.
            </p>
          </div>

          <span class="rounded-full bg-indigo-50 px-4 py-2 text-xs font-semibold text-indigo-700">
            {length(@tasks)} tarefas
          </span>
        </div>

        <%!-- Estado vazio --%>
        <div
          :if={Enum.empty?(@tasks)}
          class="rounded-2xl border border-dashed border-slate-200 bg-slate-50 px-6 py-12 text-center"
        >
          <div class="mx-auto mb-4 flex size-14 items-center justify-center rounded-2xl bg-indigo-100">
            <.icon name="hero-clipboard-document-list" class="size-7 text-indigo-600" />
          </div>

          <h3 class="font-semibold text-slate-800">
            Nenhuma tarefa por enquanto
          </h3>

          <p class="mt-2 text-sm text-slate-500">
            Adicione sua primeira tarefa para começar.
          </p>
        </div>

        <%!-- Tarefas cadastradas --%>
        <ul id="task-list" class="space-y-3">
          <li
            :for={task <- @tasks}
            id={"task-#{task.id}"}
            class={[
              "flex items-center gap-3 rounded-2xl border p-4 transition",
              if(task.completed,
                do: "border-emerald-100 bg-emerald-50/70",
                else: "border-slate-200 bg-slate-50 hover:border-indigo-200"
              )
            ]}
          >
            <% task_form =
              Task.changeset(task, %{})
              |> to_form(id: "task-#{task.id}") %>

            <.form
              for={task_form}
              phx-change="toggle_complete"
              phx-value-id={task.id}
              class="min-w-0 flex-1"
            >
              <div class="flex items-center gap-3">
                <.input
                  type="checkbox"
                  field={task_form[:completed]}
                  class="checkbox checkbox-primary size-5"
                />

                <div class="min-w-0 flex-1">
                  <label
                    for={task_form[:completed].id}
                    class={[
                      "block cursor-pointer break-words text-sm font-semibold",
                      if(task.completed,
                        do: "text-slate-400 line-through",
                        else: "text-slate-800"
                      )
                    ]}
                  >
                    {task.title}
                  </label>

                  <span class={[
                    "mt-1 inline-block text-xs",
                    if(task.completed,
                      do: "text-emerald-600",
                      else: "text-amber-600"
                    )
                  ]}>
                    {if task.completed, do: "Concluída", else: "Pendente"}
                  </span>
                </div>
              </div>
            </.form>

            <.button
              type="button"
              phx-click="delete"
              phx-value-id={task.id}
              aria-label="Excluir tarefa"
              title="Excluir tarefa"
              class="!rounded-xl !border-red-100 !bg-red-50 !px-3 !text-red-600 hover:!bg-red-100"
            >
              <.icon name="hero-trash" class="size-5" />
            </.button>
          </li>
        </ul>
      </section>

      <footer class="py-8 text-center text-xs text-slate-400">
        Desenvolvido com Elixir, Phoenix LiveView e SQLite
      </footer>
    </Layouts.app>
    """
  end
end
