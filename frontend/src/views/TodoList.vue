<template>
  <v-app class="todo-app things-app">
    <!-- Left Sidebar (Things3-style) -->
    <v-navigation-drawer
      permanent
      :width="260"
      class="things-sidebar d-flex flex-column overflow-y-auto"
    >
      <div class="sidebar-header pa-4">
        <h1 class="app-title">Inbox</h1>
        <div class="sidebar-actions">
          <v-btn variant="text" class="email-cta" @click="sendEmailToCompany" size="small">
            <v-icon left>mdi-email-outline</v-icon>
            Share
          </v-btn>
        </div>
      </div>

      <v-list nav class="px-2 things-sidebar-list">
        <v-list-item
          :active="activeList === 'myday'"
          @click="selectList('myday')"
          class="sidebar-item"
        >
          <template v-slot:prepend>
            <div class="sidebar-icon"><v-icon>mdi-weather-sunny</v-icon></div>
          </template>
          <v-list-item-title>Today</v-list-item-title>
          <template v-slot:append v-if="counts.myDay">
            <span class="badge-soft">{{ counts.myDay }}</span>
          </template>
        </v-list-item>

        <v-list-item
          :active="activeList === 'important'"
          @click="selectList('important')"
          class="sidebar-item"
        >
          <template v-slot:prepend>
            <div class="sidebar-icon"><v-icon>mdi-star</v-icon></div>
          </template>
          <v-list-item-title>Important</v-list-item-title>
          <template v-slot:append v-if="counts.important">
            <span class="badge-soft">{{ counts.important }}</span>
          </template>
        </v-list-item>

        <v-list-item
          :active="activeList === 'all'"
          @click="selectList('all')"
          class="sidebar-item"
        >
          <template v-slot:prepend>
            <div class="sidebar-icon"><v-icon>mdi-clipboard-outline</v-icon></div>
          </template>
          <v-list-item-title>Tasks</v-list-item-title>
          <template v-slot:append v-if="counts.all">
            <span class="badge-soft">{{ counts.all }}</span>
          </template>
        </v-list-item>
      </v-list>

      <div class="pa-4 hints-sidebar" style="margin-top: auto;">
        <div class="hints-bar">
          <div class="d-flex align-center ga-4 flex-wrap text-caption text-grey-darken-1">
            <span><kbd>N</kbd> New</span>
            <span><kbd>↑</kbd><kbd>↓</kbd> Navigate</span>
            <span><kbd>Space</kbd> Complete</span>
            <span><kbd>S</kbd> Star</span>
            <span><kbd>D</kbd> Today</span>
            <span><kbd>⌫</kbd> Delete</span>
            <span><kbd>/</kbd> Search</span>
            <span><kbd>Ctrl+S</kbd> Save</span>
            <span><kbd>Esc</kbd> Unfocus</span>
          </div>
        </div>
      </div>
    </v-navigation-drawer>

    <!-- Main Content -->
    <v-main class="things-main">
      <v-container fluid class="container-centered pa-6">
        <!-- Top search (moved from page header) -->
        <div class="search-top-wrapper d-flex justify-center mb-6">
          <v-text-field
            ref="searchInput"
            v-model="search"
            placeholder="Search tasks..."
            prepend-inner-icon="mdi-magnify"
            variant="outlined"
            hide-details
            clearable
            class="search-floating search-top"
            @input="onSearch"
          />
        </div>

        <!-- New Task Input (floating) -->
        <v-slide-y-transition>
          <v-text-field
            v-show="true"
            ref="newInput"
            v-model="newTitle"
            placeholder="New To‑Do…"
            prepend-inner-icon="mdi-checkbox-blank-circle-outline"
            hide-details
            class="mb-4 new-input floating"
            @keyup.enter="createTodo"
          />
        </v-slide-y-transition>

        <!-- Task List -->
        <v-list class="things-list py-0">
          <v-list-item
            v-for="todo in filteredTodos"
            :key="todo.id"
            :class="['task-row', { 'focused': focusedId === todo.id, 'completed': todo.completed }]"
            @click="focusedId = todo.id; openDetail(todo)"
          >
            <template v-slot:prepend>
              <v-btn
                icon
                class="circle-checkbox"
                :class="{ 'completed': todo.completed }"
                variant="text"
                size="small"
                @click.stop="toggleCompleted(todo)"
              >
                <v-icon v-if="todo.completed">mdi-check</v-icon>
                <v-icon v-else>mdi-checkbox-blank-circle-outline</v-icon>
              </v-btn>
            </template>

            <v-list-item-title class="task-title" :class="{ 'task-completed': todo.completed }">
              {{ todo.title }}
            </v-list-item-title>

            <template v-slot:append>
              <div class="task-actions d-flex align-center">
                <v-btn
                  icon
                  variant="text"
                  size="small"
                  class="mr-1"
                  @click.stop="toggleMyDay(todo)"
                >
                  <v-icon :color="todo.myDay ? '#C26A45' : '#94a3b8'">mdi-weather-sunny</v-icon>
                </v-btn>
                <v-btn
                  icon
                  variant="text"
                  size="small"
                  @click.stop="toggleImportant(todo)"
                >
                  <v-icon :color="todo.important ? '#C26A45' : '#94a3b8'">mdi-star</v-icon>
                </v-btn>
              </div>
            </template>
          </v-list-item>
        </v-list>

        <!-- Completed Section (unchanged semantics, restyled)
             kept the same DOM structure to avoid changing logic -->
        <v-expansion-panels class="mt-4 elevation-0" flat variant="accordion" v-if="completedTodos.length > 0">
          <v-expansion-panel elevation="0" class="border rounded-xl">
            <v-expansion-panel-title>
              <v-icon class="mr-2">mdi-check-circle</v-icon>
              Completed ({{ completedTodos.length }})
              <v-spacer></v-spacer>
              <v-btn
                icon="mdi-delete-sweep"
                color="error"
                variant="text"
                size="small"
                class="mr-2"
                @click.stop="deleteAllCompleted"
              />
            </v-expansion-panel-title>
            <v-expansion-panel-text>
              <v-list>
                <v-list-item
                  v-for="t in completedTodos"
                  :key="t.id"
                  class="completed"
                >
                  <template v-slot:prepend>
                    <v-btn
                      icon="mdi-checkbox-marked-circle"
                      color="success"
                      variant="text"
                      size="small"
                      @click.stop="toggleCompleted(t)"
                    />
                  </template>
                  <v-list-item-title class="text-decoration-line-through text-grey">
                    {{ t.title }}
                  </v-list-item-title>
                  <template v-slot:append>
                    <v-btn
                      icon
                      variant="text"
                      size="small"
                      class="mr-1"
                      @click.stop="toggleMyDay(t)"
                    >
                      <v-icon :color="t.myDay ? '#C26A45' : '#94a3b8'">mdi-weather-sunny</v-icon>
                    </v-btn>
                    <v-btn
                      icon
                      variant="text"
                      size="small"
                      class="mr-1"
                      @click.stop="toggleImportant(t)"
                    >
                      <v-icon :color="t.important ? '#C26A45' : '#94a3b8'">mdi-star</v-icon>
                    </v-btn>
                    <v-btn
                      icon="mdi-delete"
                      color="error"
                      variant="text"
                      size="small"
                      @click.stop="deleteTodo(t.id)"
                    />
                  </template>
                </v-list-item>
              </v-list>
            </v-expansion-panel-text>
          </v-expansion-panel>
        </v-expansion-panels>
      </v-container>
    </v-main>

    <!-- Detail Panel (unchanged structure; restyled by CSS tokens) -->
    <v-navigation-drawer
      v-if="detailOpen"
      location="right"
      v-model="detailOpen"
      temporary
      :width="380"
      class="detail-panel"
    >
      <v-card flat class="border" rounded="xl" @keydown="handleDetailKeydown">
        <v-card-title class="d-flex align-center pa-4">
          <v-text-field
            v-model="detail.title"
            variant="outlined"
            density="comfortable"
            hide-details
            class="mr-2"
            @keyup.enter="saveDetail"
          />
          <v-btn icon="mdi-close" variant="text" @click="closeDetail" />
        </v-card-title>

        <v-card-text class="pa-4">
          <div class="d-flex ga-2 mb-4">
            <v-btn
              :color="detail.important ? 'amber-darken-2' : 'grey'"
              :variant="detail.important ? 'flat' : 'outlined'"
              prepend-icon="mdi-star"
              @click="toggleDetailImportant"
            >
              {{ detail.important ? 'Important' : 'Mark Important' }}
            </v-btn>
            <v-btn
              :color="detail.myDay ? 'amber-darken-3' : 'grey'"
              :variant="detail.myDay ? 'flat' : 'outlined'"
              prepend-icon="mdi-weather-sunny"
              @click="toggleDetailMyDay"
            >
              {{ detail.myDay ? 'Today' : 'Add to Today' }}
            </v-btn>
          </div>

          <v-textarea
            v-model="detail.notes"
            label="Notes"
            variant="outlined"
            rows="6"
            hide-details
            @keydown="handleDetailKeydown"
          />
        </v-card-text>

        <v-card-actions class="pa-4 pt-0">
          <v-btn
            color="primary"
            variant="flat"
            prepend-icon="mdi-content-save"
            @click="saveDetail"
          >
            Save
          </v-btn>
          <v-btn
            color="error"
            variant="text"
            prepend-icon="mdi-delete"
            @click="deleteDetail"
          >
            Delete
          </v-btn>
        </v-card-actions>
      </v-card>
    </v-navigation-drawer>

    <!-- Email Dialog -->
    <v-dialog v-model="emailDialog" max-width="480">
      <v-card flat border rounded="xl" class="elevation-0" style="border-color: rgba(0,0,0,0.05) !important;">
        <v-card-title class="pa-4 bg-grey-lighten-4 d-flex align-center">
          <v-icon color="primary" class="mr-2">mdi-email</v-icon>
          Share List via Email
        </v-card-title>
        <v-divider></v-divider>
        <v-card-text class="pa-5">
          <p class="text-body-2 text-medium-emphasis mb-4">
            Send the current task list to an email address.
          </p>
          <v-text-field
            v-model="emailAddress"
            label="Email address"
            placeholder="recipient@example.com"
            variant="outlined"
            density="comfortable"
            hide-details
            prepend-inner-icon="mdi-email-outline"
            @keyup.enter="sendEmail"
            :error="emailError"
          ></v-text-field>
          <v-expand-transition>
            <div v-if="emailError" class="text-caption text-error mt-2">
              Please enter a valid email address.
            </div>
          </v-expand-transition>
        </v-card-text>
        <v-card-actions class="px-5 pb-5">
          <v-spacer></v-spacer>
          <v-btn variant="text" color="grey-darken-1" @click="closeEmailDialog" :disabled="sending">Cancel</v-btn>
          <v-btn color="primary" variant="flat" @click="sendEmail" :loading="sending" class="px-6">Send</v-btn>
        </v-card-actions>
      </v-card>
    </v-dialog>

    <!-- Global Snackbar -->
    <v-snackbar
      v-model="snackbar.show"
      :color="snackbar.color"
      :timeout="snackbar.timeout"
      location="bottom center"
    >
      {{ snackbar.message }}
      <template v-slot:actions>
        <v-btn variant="text" @click="snackbar.show = false">Close</v-btn>
      </template>
    </v-snackbar>

  </v-app>
</template>

<script setup>
import { ref, reactive, computed, onMounted, onBeforeUnmount } from 'vue'
import { todoService } from '@/services/todoService'

// State
const todos = ref([])
const activeList = ref('all')

// Email share dialog state
const emailDialog = ref(false)
const emailAddress = ref('')
const emailError = ref(false)
const sending = ref(false)

// Snackbar
const snackbar = reactive({ show: false, message: '', color: 'success', timeout: 3000 })

function openEmailDialog() {
  emailAddress.value = ''
  emailError.value = false
  emailDialog.value = true
}

async function sendEmailToCompany() {
  await sendEmailDirectly('guts.lee@samsung.com')
}

async function sendEmailDirectly(email) {
  sending.value = true
  try {
    await todoService.sendEmail(email)
    snackbar.message = '메일이 성공적으로 전송되었습니다.'
    snackbar.color = 'success'
    snackbar.show = true
  } catch (err) {
    console.error('sendEmailDirectly', err)
    snackbar.message = err?.response?.data?.message || '메일 전송에 실패했습니다.'
    snackbar.color = 'error'
    snackbar.show = true
  } finally {
    sending.value = false
  }
}

function closeEmailDialog() {
  emailDialog.value = false
}

function validateEmail(email) {
  const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/
  return re.test(email)
}

async function sendEmail() {
  if (!validateEmail(emailAddress.value)) {
    emailError.value = true
    return
  }
  emailError.value = false
  sending.value = true
  try {
    await todoService.sendEmail(emailAddress.value)
    snackbar.message = 'Email sent successfully.'
    snackbar.color = 'success'
    snackbar.show = true
    emailDialog.value = false
  } catch (err) {
    console.error('sendEmail', err)
    snackbar.message = err?.response?.data?.message || 'Failed to send email.'
    snackbar.color = 'error'
    snackbar.show = true
  } finally {
    sending.value = false
  }
}


const counts = reactive({ myDay: 0, important: 0, all: 0 })
const search = ref('')
const newTitle = ref('')
const focusedId = ref(null)

const detail = reactive({ id: null, title: '', notes: '', important: false, myDay: false })
const detailOpen = ref(false)

const detailPanel = ref(null)
const newInput = ref(null)
const searchInput = ref(null)

// Helpers
function loadCounts() {
  counts.all = todos.value.length
  counts.important = todos.value.filter(t => t.important).length
  counts.myDay = todos.value.filter(t => t.myDay).length
}

async function loadTodos(preserveFocus = false) {
  try {
    let res
    if (activeList.value === 'myday') res = await todoService.getMyDay()
    else if (activeList.value === 'important') res = await todoService.getImportant()
    else res = await todoService.getTodos()
    todos.value = res || []
    loadCounts()

    // Only set focus if not preserving current focus
    if (!preserveFocus) {
      const uncompleted = todos.value.filter(t => !t.completed)
      if (uncompleted.length > 0) {
        focusedId.value = uncompleted[0].id
      } else {
        focusedId.value = null
      }
    }
  } catch (e) {
    console.error('loadTodos', e)
  }
}

const filteredTodos = computed(() => {
  if (!search.value) return todos.value.filter(t => !t.completed)
  const q = search.value.toLowerCase()
  return todos.value.filter(t => !t.completed && (t.title.toLowerCase().includes(q) || (t.notes || '').toLowerCase().includes(q)))
})

const completedTodos = computed(() => todos.value.filter(t => t.completed))

function selectList(name) {
  activeList.value = name
  loadTodos()
}

function focusTask(id) { focusedId.value = id }

function focusNew() { newInput.value && newInput.value.focus() }

async function createTodo() {
  if (!newTitle.value.trim()) return
  const payload = { title: newTitle.value.trim() }
  try {
    const created = await todoService.create(payload)
    newTitle.value = ''
    await loadTodos()
    if (created && created.id) focusedId.value = created.id
  } catch (e) { console.error(e) }
}

async function toggleCompleted(todo) {
  // 낙관적 업데이트
  todo.completed = !todo.completed
  loadCounts()
  
  try {
    await todoService.toggleCompleted(todo.id)
  } catch (e) {
    // 실패 시 롤백
    todo.completed = !todo.completed
    loadCounts()
    console.error(e)
  }
}

async function toggleImportant(todo) {
  // 낙관적 업데이트
  todo.important = !todo.important
  loadCounts()
  
  try {
    await todoService.toggleImportant(todo.id)
  } catch (e) {
    // 실패 시 롤백
    todo.important = !todo.important
    loadCounts()
    console.error('toggleImportant error:', e)
  }
}

async function toggleMyDay(todo) {
  // 낙관적 업데이트
  todo.myDay = !todo.myDay
  loadCounts()
  
  try {
    await todoService.toggleMyDay(todo.id)
  } catch (e) {
    // 실패 시 롤백
    todo.myDay = !todo.myDay
    loadCounts()
    console.error('toggleMyDay error:', e)
  }
}

async function deleteTodo(id) {
  try {
    await todoService.delete(id)
    if (detail.id === id) closeDetail()
    await loadTodos(true)
  } catch (e) { console.error(e) }
}

async function deleteAllCompleted() {
  try {
    await todoService.deleteAllCompleted()
    await loadTodos()
  } catch (e) {
    console.error('deleteAllCompleted error:', e)
  }
}


function openDetail(todo) {
  detail.id = todo.id
  detail.title = todo.title
  detail.notes = todo.notes || ''
  detail.important = !!todo.important
  detail.myDay = !!todo.myDay
  detailOpen.value = true
}

function closeDetail() {
  detailOpen.value = false
}

async function saveDetail() {
  if (!detail.id) return
  const payload = { title: detail.title, notes: detail.notes, important: detail.important, myDay: detail.myDay }
  try {
    await todoService.update(detail.id, payload)
    await loadTodos()
    closeDetail()
  } catch (e) {
    console.error('saveDetail error:', e)
  }
}

async function handleDetailKeydown(e) {
  if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 's') {
    e.preventDefault()
    await saveDetail()
  }
}

async function deleteDetail() {
  if (!detail.id) return
  try {
    await todoService.delete(detail.id)
    await loadTodos()
    closeDetail()
  } catch (e) { console.error(e) }
}

async function toggleDetailImportant() {
  detail.important = !detail.important
}

async function toggleDetailMyDay() {
  detail.myDay = !detail.myDay
}

function onSearch() { /* debounce could be added */ }

// Keyboard handling
function handleGlobalKey(e) {
  const tag = (e.target && e.target.tagName) || ''
  const isInput = ['INPUT', 'TEXTAREA', 'SELECT'].includes(tag) || e.target.isContentEditable

  // ESC to blur/unfocus from input
  if (e.key === 'Escape') {
    if (isInput) {
      e.target.blur()
      return
    }
    // Close detail panel on ESC
    if (detailOpen.value) {
      closeDetail()
      return
    }
  }

  if (isInput) return
  const key = e.key.toLowerCase()

  // N: Focus new task input
  if (key === 'n' && !e.ctrlKey && !e.metaKey) {
    e.preventDefault()
    if (newInput.value) {
      newInput.value.focus()
      focusedId.value = null
    }
    return
  }

  // Space/E: Toggle complete
  if (key === ' ' || key === 'e') {
    e.preventDefault()
    if (focusedId.value) {
      const t = todos.value.find(x => x.id === focusedId.value)
      if (t) toggleCompleted(t)
    }
    return
  }

  // S: Toggle star (important)
  if (key === 's') {
    e.preventDefault()

    // If no focus, select first visible (filtered) task
    if (!focusedId.value) {
      const firstTodo = filteredTodos.value[0]
      if (firstTodo) focusedId.value = firstTodo.id
    }

    if (focusedId.value) {
      const t = todos.value.find(x => x.id === focusedId.value)
      if (t) toggleImportant(t)
    }
    return
  }

  // D: Toggle My Day
  if (key === 'd') {
    e.preventDefault()

    // If no focus, select first visible (filtered) task
    if (!focusedId.value) {
      const firstTodo = filteredTodos.value[0]
      if (firstTodo) focusedId.value = firstTodo.id
    }

    if (focusedId.value) {
      const t = todos.value.find(x => x.id === focusedId.value)
      if (t) toggleMyDay(t)
    }
    return
  }

  // Backspace: Delete task
  if (key === 'backspace' || key === 'delete') {
    e.preventDefault()
    if (focusedId.value) {
      const t = todos.value.find(x => x.id === focusedId.value)
      if (t) deleteTodo(t.id)
    }
    return
  }

  // Slash: Focus search
  if (key === '/') {
    e.preventDefault()
    if (searchInput.value) {
      searchInput.value.focus()
      focusedId.value = null
    }
    return
  }

  // Enter: Open detail panel
  if (key === 'enter') {
    e.preventDefault()
    if (focusedId.value) {
      const t = todos.value.find(x => x.id === focusedId.value)
      if (t) openDetail(t)
    }
    return
  }

  // Arrow keys: Navigate tasks
  if (e.key === 'ArrowUp' || e.key === 'ArrowDown') {
    e.preventDefault()
    const currentTodos = filteredTodos.value
    if (currentTodos.length === 0) return

    const currentIndex = currentTodos.findIndex(t => t.id === focusedId.value)
    let nextIndex

    if (e.key === 'ArrowDown') {
      // Move down: if no focus, select first; otherwise move to next
      nextIndex = currentIndex === -1 ? 0 : Math.min(currentIndex + 1, currentTodos.length - 1)
    } else {
      // Move up: if no focus, select first; otherwise move to previous (but not below 0)
      nextIndex = currentIndex === -1 ? 0 : Math.max(currentIndex - 1, 0)
    }

    focusedId.value = currentTodos[nextIndex].id
    return
  }
}

onMounted(() => {
  detailOpen.value = false
  loadTodos()
  window.addEventListener('keydown', handleGlobalKey)
})

onBeforeUnmount(() => {
  window.removeEventListener('keydown', handleGlobalKey)
})
</script>

<style scoped>
/* Layout */
.todo-app { min-height: 100vh; }

.things-sidebar { border-right: 1px solid var(--divider); background: transparent; }
.sidebar-header { display:flex; align-items:center; justify-content:space-between; }
.app-title { font-family: var(--font-display); font-size: 20px; color: var(--text-primary); margin: 0; }

.things-sidebar-list { padding-top: 8px; }
.sidebar-item { padding: 10px 12px; border-radius: 12px; transition: background var(--transition-short) ease, transform var(--transition-short) ease; }
.sidebar-item:hover { background: var(--surface-variant); transform: translateY(-1px); }
.sidebar-item.v-list-item--active { background: var(--accent-08) !important; }
.sidebar-icon { width: 36px; height: 36px; display:flex; align-items:center; justify-content:center; border-radius: 10px; color: var(--accent-700); }

.badge-soft { background: rgba(0,0,0,0.04); color: var(--text-muted); padding: 6px 10px; border-radius: 999px; font-weight:600; font-size:13px; }

.things-main { padding-top: var(--space-4); }
.page-header .page-title { font-family: var(--font-display); font-size: 28px; margin: 0; }
.page-subtitle { color: var(--text-muted); font-size: 13px; margin-top: 6px; }

/* Search & New Todo */
.search-floating .v-field { border-radius: 12px; padding: 6px; min-width: 220px; background: var(--surface); }
.new-todo-cta { color: var(--accent); font-weight:600; }
.new-input.floating .v-field { border-radius: 14px; padding: 8px 12px; box-shadow: var(--shadow-subtle); border: 1px solid var(--border); }

/* Task rows */
.things-list { max-width: 880px; }
.task-row { display:flex; align-items:center; padding: 12px 14px; border-bottom: 1px solid var(--divider); transition: background var(--transition-medium) ease, transform var(--transition-short) ease; }
.task-row:hover { background: var(--surface-variant); transform: translateY(-2px); }
.task-row.focused { background: linear-gradient(90deg, var(--accent-08), transparent); box-shadow: var(--shadow-subtle); border-left: 4px solid var(--accent); }

.circle-checkbox { width:40px; height:40px; border-radius: 999px; display:flex; align-items:center; justify-content:center; border: 1px solid var(--border); transition: background var(--transition-short) ease, border-color var(--transition-short) ease; }
.circle-checkbox:hover { background: var(--accent-08); border-color: var(--accent-08); }
.circle-checkbox.completed { background: var(--accent); color: white; border-color: transparent; }

.task-title { font-size: 16px; font-weight: 500; color: var(--text-primary); }
.task-title.task-completed { text-decoration: line-through; opacity: 0.6; color: var(--text-muted); }

.task-actions .v-btn { color: var(--text-muted); }

.detail-panel { border-left: 1px solid var(--divider); }

/* Kbd */
.hints-bar kbd { background: transparent; border: 1px solid rgba(0,0,0,0.04); padding: 3px 6px; border-radius: 6px; font-size:12px; color:var(--text-muted); }

/* Focus & motion improvements */
.v-text-field .v-field { transition: box-shadow var(--transition-medium) ease, border-color var(--transition-short) ease; }
.v-text-field.v-text-field--focused .v-field { box-shadow: var(--shadow-focus); border-color: var(--accent-08); }

@media (max-width: 768px) {
  .things-sidebar { display:none; }
  .container-centered { padding: 16px; }
}
</style>
