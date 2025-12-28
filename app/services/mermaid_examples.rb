# app/services/mermaid_examples.rb
class MermaidExamples
  def self.groups
    [
      ["Flowchart", [
        ["Basique", <<~MD.strip],
```mermaid
        flowchart LR
          A[Idée] --> B[Note]
          B --> C[Projet]
          C --> D[Gantt]
```
MD
      ],
        ["Décision", <<~MD.strip],
```mermaid
        flowchart TD
          Start --> Q{Go?}
          Q -->|Yes| A[Run]
          Q -->|No| B[Stop]
```

        MD
        ],

          ["Sequence", [
            ["Login", <<~MD.strip],
```mermaid
        sequenceDiagram
          autonumber
          User->>App: Open
          App-->>User: Render page
          User->>App: Submit form
          App-->>User: OK
```

        MD
        ]],

          ["Class", [
            ["Models", <<~MD.strip],
```mermaid    
        classDiagram
          class Project {
            +string name
            +string status
          }
          class Task {
            +string title
            +date start_on
            +date due_on
            +int progress
          }
          Project "1" --> "many" Task
```

        MD
        ]],

          ["State", [
            ["Task status", <<~MD.strip],
```mermaid
        stateDiagram-v2
          [*] --> todo
          todo --> doing
          doing --> done
          done --> [*]
```

        MD
        ]],

          ["ERD", [
            ["Simple", <<~MD.strip],
```mermaid
        erDiagram
          PROJECT ||--o{ TASK : has
          PROJECT {
            int id
            string name
            string status
          }
          TASK {
            int id
            int project_id
            string title
            date start_on
            date due_on
            int progress
          }
```

        MD
        ]],

          ["Gantt (Mermaid)", [
            ["Roadmap", <<~MD.strip],
```mermaid
        gantt
          title Roadmap
          dateFormat  YYYY-MM-DD
          section Phase 1
          Setup :done, 2025-12-27, 3d
          MVP   :active, 2025-12-30, 5d
          section Phase 2
          Polish:         2026-01-06, 4d
```

        MD
        ]],

          ["Mindmap", [
            ["Ideas", <<~MD.strip],
```mermaid
        mindmap
          root((Blocnotes))
            Notes
              Markdown
              Mermaid
            Projets
              Tasks
              Gantt
```

        MD
        ]]
      ]
    end
  end