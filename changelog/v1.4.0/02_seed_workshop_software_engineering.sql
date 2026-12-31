--liquibase formatted sql

--changeset luminia-architect:02-seed-workshop-software-engineering runInTransaction:true splitStatements:false
--comment: Seed inicial Fase 1 - Taller General de Ingenieria de Software (8 episodios, PUBLISHED, idempotente)

DO $$
DECLARE
    v_career_id INTEGER;
    v_workshop_id UUID := '10000000-0000-4000-8000-000000000001';
BEGIN
    SELECT id INTO v_career_id
    FROM careers
    WHERE name = 'Ingeniería de Software'
    LIMIT 1;

    IF v_career_id IS NULL THEN
        RAISE NOTICE 'Carrera Ingeniería de Software no encontrada; se omite seed del taller.';
        RETURN;
    END IF;

    INSERT INTO career_workshops (
        id, career_id, parent_workshop_id, workshop_type, slug,
        title, subtitle, summary, specialization_tag, badge_name,
        episode_count, estimated_minutes, key_cost, status,
        riasec_weights, created_by, updated_by, published_at, version
    ) VALUES (
        v_workshop_id,
        v_career_id,
        NULL,
        'GENERAL',
        'ingenieria-de-software-general',
        'Ingeniería de Software: Más allá del código',
        'Descubre cómo se diseñan las apps que usas cada día y si esta carrera va contigo.',
        'Recorrido práctico de 8 episodios sin notas ni exámenes: mitos reales, lógica de equipo, herramientas del día a día, fallos en vivo, primeros ciclos con IA en Perú, un Mini-Reto práctico y tu Termómetro Vocacional.',
        NULL,
        'Explorador de Ingeniería de Software',
        8,
        28,
        0,
        'PUBLISHED',
        '{"I": 2, "R": 1, "C": 1}'::jsonb,
        'seed-v1.4.0',
        'seed-v1.4.0',
        CURRENT_TIMESTAMP,
        1
    )
    ON CONFLICT (slug) DO NOTHING;

    -- Episodio 1: Que hace realmente un Ingeniero de Software? (MYTH_VS_REALITY + ORDER_STEPS)
    INSERT INTO workshop_episodes (id, workshop_id, episode_number, episode_type, title, teaser, content_json)
    VALUES (
        '10000000-0000-4000-8000-000000000101',
        v_workshop_id,
        1,
        'CONTENT',
        '¿Qué hace realmente un Ingeniero de Software?',
        'En 3 minutos verás qué problemas resuelve de verdad, qué mitos son falsos y cómo es un día trabajando en equipo.',
        $ep1${
          "schemaVersion": "1.0",
          "blocks": [
            {
              "blockIndex": 1,
              "cards": [
                {
                  "cardIndex": 1,
                  "title": "Mucho más que escribir código",
                  "body": "Cuando abres Yape, Spotify o TikTok y todo carga en un segundo, no hubo solo alguien tecleando código sin parar. Detrás hay personas tomando decisiones reales de velocidad, seguridad y facilidad de uso para que millones de usuarios usen la app sin que se trabe. El código importa muchísimo, pero primero importa resolver bien el problema.",
                  "highlight": "primero importa resolver bien el problema",
                  "glossary": []
                },
                {
                  "cardIndex": 2,
                  "title": "Qué hace realmente este rol",
                  "body": "Un ingeniero de software diseña, construye y mejora sistemas digitales que solucionan problemas reales en banca, salud, transporte o educación. Programar es su herramienta principal, igual que un bisturí para un cirujano experimentado, pero su verdadero valor cotidiano está en ordenar ideas, anticipar fallos posibles y elegir siempre la solución más simple que funcione bien.",
                  "highlight": "Programar es su herramienta principal",
                  "glossary": []
                },
                {
                  "cardIndex": 3,
                  "title": "No todo el día se programa",
                  "body": "En un equipo real, muchos profesionales pasan cerca de la mitad de su jornada escribiendo código nuevo. La otra mitad la dedican a investigar errores raros, revisar soluciones de sus compañeros, planificar funciones nuevas y conversar con diseñadores o usuarios reales. Si creías que era un trabajo totalmente solitario, la realidad te puede sorprender bastante.",
                  "highlight": "la mitad de su jornada escribiendo código",
                  "glossary": []
                }
              ],
              "dynamic": {
                "type": "MYTH_VS_REALITY",
                "prompt": "Pon a prueba tu instinto con lo que acabas de ver.",
                "sourceCardIndexes": [1, 2, 3],
                "items": [
                  {
                    "statement": "Casi no hablas con otras personas en todo el día.",
                    "isReal": false,
                    "explanation": "Coordinas a diario con diseñadores, testers y otras personas del equipo."
                  },
                  {
                    "statement": "Entender el problema pesa tanto como saber programar.",
                    "isReal": true,
                    "explanation": "Sin entender bien el problema, terminas construyendo algo que nadie necesita."
                  },
                  {
                    "statement": "Solo sirve para hacer redes sociales o videojuegos.",
                    "isReal": false,
                    "explanation": "También mueve hospitales, bancos, transporte, colegios y comercios."
                  }
                ]
              }
            },
            {
              "blockIndex": 2,
              "cards": [
                {
                  "cardIndex": 4,
                  "title": "Arrancando el día en equipo",
                  "body": "Imagina las nueve y media de la mañana en una empresa de pagos en Lima. El día suele empezar con una charla corta de quince minutos llamada Daily, donde cada persona cuenta qué avanzó ayer, qué hará hoy y si algo la tiene trabada. Así el equipo detecta bloqueos rápido antes de perder una semana entera.",
                  "highlight": "charla corta de quince minutos",
                  "glossary": [
                    { "term": "Daily", "definition": "Reunión breve diaria para sincronizar avances y pedir ayuda a tiempo." }
                  ]
                },
                {
                  "cardIndex": 5,
                  "title": "Investigar antes de tocar nada",
                  "body": "Si usuarios con un celular antiguo reportan que el pago falla, nadie se pone a adivinar al azar. Primero se reproduce el error, se revisan los registros llamados logs y se aísla la causa exacta. Cambiar líneas sin entender qué pasó suele romper otra parte de la app y hace el problema el doble de grande.",
                  "highlight": "se aísla la causa exacta",
                  "glossary": [
                    { "term": "logs", "definition": "Mensajes automáticos que guarda la app para contar qué pasó cuando falló." }
                  ]
                },
                {
                  "cardIndex": 6,
                  "title": "Revisar en equipo evita sustos",
                  "body": "Antes de subir el arreglo para todos los usuarios, otra persona del equipo lee el cambio y hace preguntas o sugiere mejoras. A eso se le llama Code Review. En esta carrera equivocarse es completamente normal; la diferencia profesional está en trabajar con calma y tener revisiones que atrapen errores antes de afectar a alguien.",
                  "highlight": "equivocarse es completamente normal",
                  "glossary": [
                    { "term": "Code Review", "definition": "Revisión de código hecha por un compañero antes de publicar un cambio." }
                  ]
                }
              ],
              "dynamic": {
                "type": "ORDER_STEPS",
                "prompt": "Ordena los pasos que seguirías ante un fallo real en pagos.",
                "sourceCardIndexes": [4, 5, 6],
                "steps": [
                  { "id": "s1", "label": "Reproducir el error y revisar logs" },
                  { "id": "s2", "label": "Corregir únicamente la causa encontrada" },
                  { "id": "s3", "label": "Pedir un Code Review antes de publicar" }
                ],
                "correctOrder": ["s1", "s2", "s3"],
                "explanation": "Investigar primero, arreglar después y validar con el equipo reduce fallos en vivo."
              }
            }
          ],
          "closure": {
            "prompt": "Si un amigo te dice que programar es estar ocho horas solo frente a una pantalla negra, ¿qué le responderías en una o dos frases?",
            "placeholder": "Escribe tu idea o toca el micrófono para dictarla...",
            "maxChars": 400
          }
        }$ep1$::jsonb
    )
    ON CONFLICT (workshop_id, episode_number) DO NOTHING;

    -- Episodio 2: Pensar antes de programar (SPOT_THE_FLAW + ORDER_STEPS)
    INSERT INTO workshop_episodes (id, workshop_id, episode_number, episode_type, title, teaser, content_json)
    VALUES (
        '10000000-0000-4000-8000-000000000102',
        v_workshop_id,
        2,
        'CONTENT',
        'Pensar antes de programar',
        'Aprenderás cómo se divide un problema gigante en piezas chicas y por qué preguntar qué puede salir mal ahorra horas.',
        $ep2${
          "schemaVersion": "1.0",
          "blocks": [
            {
              "blockIndex": 1,
              "cards": [
                {
                  "cardIndex": 1,
                  "title": "Un algoritmo no da miedo",
                  "body": "Aunque la palabra suene complicada, un algoritmo es simplemente una lista ordenada de pasos claros para resolver algo, parecida a una receta de cocina sin espacio para dudas. Si le dices a una computadora prepara un sándwich, fallará. Necesita instrucciones exactas: qué ingrediente tomar primero, cuánto cortar y qué hacer si falta pan en la mesa.",
                  "highlight": "lista ordenada de pasos claros",
                  "glossary": [
                    { "term": "algoritmo", "definition": "Secuencia precisa de pasos que lleva de un problema a una solución." }
                  ]
                },
                {
                  "cardIndex": 2,
                  "title": "Partir lo gigante en piezas",
                  "body": "Nadie programa una app completa de una sola sentada porque sería imposible de manejar bien. Los ingenieros dividen el reto en piezas pequeñas: primero iniciar sesión, luego mostrar el catálogo, después armar el carrito y al final confirmar el pago. Resolver bloques chicos permite probar cada parte por separado y avanzar sin perder el control.",
                  "highlight": "dividen el reto en piezas pequeñas",
                  "glossary": []
                },
                {
                  "cardIndex": 3,
                  "title": "Los casos borde siempre aparecen",
                  "body": "En la vida real las personas no siguen el camino ideal. Alguien presiona pagar dos veces, se queda sin señal en el bus o intenta pedir en un local cerrado. A esas situaciones raras se les llama edge cases. Preverlas antes de lanzar evita cobros duplicados, pantallas congeladas y usuarios molestos que desinstalan la aplicación.",
                  "highlight": "Preverlas antes de lanzar",
                  "glossary": [
                    { "term": "edge cases", "definition": "Situaciones poco comunes o extremas que pueden romper una función." }
                  ]
                }
              ],
              "dynamic": {
                "type": "SPOT_THE_FLAW",
                "prompt": "Una app de delivery tiene estos tres pasos. Toca el que esconde un fallo real.",
                "sourceCardIndexes": [1, 2, 3],
                "options": [
                  { "id": "a", "label": "Mostrar los platos disponibles del restaurante" },
                  { "id": "b", "label": "Cobrar el pedido sin revisar si el local sigue abierto" },
                  { "id": "c", "label": "Mostrar el resumen del pedido antes de confirmar" }
                ],
                "correctOptionId": "b",
                "explanation": "Siempre debes validar casos límite como locales cerrados antes de cobrar al usuario."
              }
            },
            {
              "blockIndex": 2,
              "cards": [
                {
                  "cardIndex": 4,
                  "title": "Entradas, reglas y salidas claras",
                  "body": "Casi cualquier programa puede pensarse en tres preguntas simples: qué datos entran, qué reglas se aplican y qué resultado sale. En una calculadora de promedio escolar entran tus notas, se calcula la suma con los pesos del curso y sale el resultado final. Cuando defines bien esas tres partes, la solución se vuelve muchísimo más ordenada.",
                  "highlight": "qué datos entran, qué reglas se aplican",
                  "glossary": []
                },
                {
                  "cardIndex": 5,
                  "title": "Hacer un boceto antes de codificar",
                  "body": "Muchos estudiantes quieren abrir el editor de inmediato, pero los profesionales suelen dibujar primero el flujo en papel o en una pizarra virtual. Un diagrama simple toma diez minutos y te deja descubrir pasos repetidos o decisiones confusas antes de escribir código. Cambiar una flecha en un papel cuesta segundos; reescribir un sistema cuesta semanas.",
                  "highlight": "dibujar primero el flujo en papel",
                  "glossary": []
                },
                {
                  "cardIndex": 6,
                  "title": "Probar con ejemplos raros temprano",
                  "body": "Una buena costumbre de ingeniería es imaginar qué podría romper tu propia idea desde temprano. ¿Qué pasa si alguien deja un campo vacío, escribe letras donde van números o pone una fecha pasada? Pensar así no significa ser pesimista; al contrario, te da tranquilidad porque tu app responde con mensajes claros en lugar de colapsar inesperadamente.",
                  "highlight": "tu app responde con mensajes claros",
                  "glossary": []
                }
              ],
              "dynamic": {
                "type": "ORDER_STEPS",
                "prompt": "Vas a crear un recordatorio de tareas escolares. Ordena tu planificación.",
                "sourceCardIndexes": [4, 5, 6],
                "steps": [
                  { "id": "s1", "label": "Definir qué datos entran y qué aviso sale" },
                  { "id": "s2", "label": "Dibujar el flujo sencillo en papel" },
                  { "id": "s3", "label": "Anotar qué pasa si alguien no pone fecha" }
                ],
                "correctOrder": ["s1", "s2", "s3"],
                "explanation": "Definir datos, bocetar el flujo y pensar en errores evita rehacer trabajo luego."
              }
            }
          ],
          "closure": {
            "prompt": "Elige una app que uses todos los días y menciona un problema escondido o caso raro que sus creadores tuvieron que prever.",
            "placeholder": "Ej: en una app de transporte, cuando el conductor cancela a mitad de camino...",
            "maxChars": 400
          }
        }$ep2$::jsonb
    )
    ON CONFLICT (workshop_id, episode_number) DO NOTHING;

    -- Episodio 3: La caja de herramientas del dia a dia (CONCEPT_MATCH + MYTH_VS_REALITY)
    INSERT INTO workshop_episodes (id, workshop_id, episode_number, episode_type, title, teaser, content_json)
    VALUES (
        '10000000-0000-4000-8000-000000000103',
        v_workshop_id,
        3,
        'CONTENT',
        'La caja de herramientas del día a día',
        'Entenderás en simple cómo se arma una app moderna: pantalla, cerebro interno, memoria, APIs, Git y la nube.',
        $ep3${
          "schemaVersion": "1.0",
          "blocks": [
            {
              "blockIndex": 1,
              "cards": [
                {
                  "cardIndex": 1,
                  "title": "Lo que ves: el Frontend",
                  "body": "El Frontend es toda la parte visual con la que interactúas en tu celular o laptop: botones, menús, animaciones, colores y formularios. Quienes trabajan aquí se aseguran de que la aplicación se entienda sin leer un manual, funcione bien en pantallas pequeñas y responda rápido cuando tocas un botón o deslizas una tarjeta con el dedo.",
                  "highlight": "toda la parte visual con la que interactúas",
                  "glossary": [
                    { "term": "Frontend", "definition": "Parte visible de una web o app que usa directamente la persona." }
                  ]
                },
                {
                  "cardIndex": 2,
                  "title": "El cerebro oculto: el Backend",
                  "body": "Detrás de cada botón existe el Backend, que funciona como la cocina invisible de un buen restaurante. Ahí viven las reglas importantes: comprobar tu contraseña, calcular un descuento, verificar si hay saldo disponible o decidir qué video recomendarte después. No se ve en pantalla, pero garantiza que todo ocurra de forma segura y sin trampas.",
                  "highlight": "la cocina invisible de un restaurante",
                  "glossary": [
                    { "term": "Backend", "definition": "Lógica interna en servidores que procesa datos, reglas y seguridad." }
                  ]
                },
                {
                  "cardIndex": 3,
                  "title": "La memoria: Base de Datos",
                  "body": "Si cierras una app y al volver siguen ahí tus chats, tus notas o tus listas de música, es gracias a la Base de Datos. Su trabajo diario es guardar información ordenada para encontrarla en milisegundos incluso cuando existen millones de registros. Una buena estructura evita perder información valiosa y hace que las búsquedas vuelen.",
                  "highlight": "guardar información ordenada para encontrarla en milisegundos",
                  "glossary": [
                    { "term": "Base de Datos", "definition": "Sistema organizado donde una app almacena y consulta su información." }
                  ]
                }
              ],
              "dynamic": {
                "type": "CONCEPT_MATCH",
                "prompt": "Une cada necesidad cotidiana con la pieza correcta de una app.",
                "sourceCardIndexes": [1, 2, 3],
                "pairs": [
                  { "id": "p1", "left": "Que un botón se vea claro en celular", "right": "Frontend" },
                  { "id": "p2", "left": "Validar si una cuenta tiene saldo real", "right": "Backend" },
                  { "id": "p3", "left": "Recordar tus mensajes al volver mañana", "right": "Base de Datos" }
                ],
                "successFeedback": "¡Exacto! Casi cualquier app moderna combina estas tres piezas en equipo."
              }
            },
            {
              "blockIndex": 2,
              "cards": [
                {
                  "cardIndex": 4,
                  "title": "APIs: el puente entre apps",
                  "body": "Cuando una tienda online muestra un mapa de Google o permite pagar con tarjeta, no inventó esos servicios desde cero. Usa una API, que funciona como un mesero confiable que lleva un pedido de un sistema a otro y regresa con la respuesta. Gracias a las APIs, equipos pequeños pueden crear soluciones potentes en menos tiempo.",
                  "highlight": "un mesero confiable que lleva un pedido",
                  "glossary": [
                    { "term": "API", "definition": "Contrato que permite que dos programas conversen e intercambien datos." }
                  ]
                },
                {
                  "cardIndex": 5,
                  "title": "Git: la máquina del tiempo",
                  "body": "Imagina editar un trabajo en equipo donde cinco personas modifican el mismo documento sin pisarse entre ellas. Para eso existe Git: guarda cada versión del código con fecha, autor y motivo del cambio. Si algo deja de funcionar después de una actualización, el equipo puede regresar al estado anterior en segundos y entender exactamente qué cambió.",
                  "highlight": "guarda cada versión del código",
                  "glossary": [
                    { "term": "Git", "definition": "Herramienta para guardar el historial de cambios y trabajar en equipo." }
                  ]
                },
                {
                  "cardIndex": 6,
                  "title": "La nube: servidores alquilados",
                  "body": "Hoy casi ninguna empresa compra cuartos llenos de computadoras para lanzar una app. En lugar de eso alquila potencia de cómputo en la nube, pagando solo por lo que usa. Si una campaña escolar o un concierto multiplica por diez los visitantes, la nube agranda los recursos automáticamente y luego vuelve a reducirse para ahorrar dinero.",
                  "highlight": "pagando solo por lo que usa",
                  "glossary": [
                    { "term": "nube", "definition": "Servidores remotos que se alquilan por internet para alojar apps y datos." }
                  ]
                }
              ],
              "dynamic": {
                "type": "SPOT_THE_FLAW",
                "prompt": "Un equipo prepara el lanzamiento de su app en producción. Toca el paso que tiene el error.",
                "sourceCardIndexes": [4, 5, 6],
                "options": [
                  { "id": "a", "label": "Conectar los mapas usando una API externa confiable" },
                  { "id": "b", "label": "Trabajar todos en una sola carpeta sin usar Git ni historial de versiones" },
                  { "id": "c", "label": "Alojar el sistema en la nube para escalar si suben las visitas" }
                ],
                "correctOptionId": "b",
                "explanation": "Sin Git no puedes volver a una versión estable ni coordinar cambios sin pisar el trabajo de otros."
              }
            }
          ],
          "closure": {
            "prompt": "De estas piezas (lo visual, la lógica interna, la memoria o conectar servicios), ¿cuál te dio más curiosidad probar primero y por qué?",
            "placeholder": "Cuéntame cuál llamó más tu atención...",
            "maxChars": 400
          }
        }$ep3$::jsonb
    )
    ON CONFLICT (workshop_id, episode_number) DO NOTHING;

    -- Episodio 4: No trabajas solo (CONCEPT_MATCH + MINI_DIALOGUE)
    INSERT INTO workshop_episodes (id, workshop_id, episode_number, episode_type, title, teaser, content_json)
    VALUES (
        '10000000-0000-4000-8000-000000000104',
        v_workshop_id,
        4,
        'CONTENT',
        'No trabajas solo',
        'Conoce quién más participa en crear una app real y cómo se negocian prioridades sin perder la calma.',
        $ep4${
          "schemaVersion": "1.0",
          "blocks": [
            {
              "blockIndex": 1,
              "cards": [
                {
                  "cardIndex": 1,
                  "title": "Diseño UX: entender a las personas",
                  "body": "Antes de construir una pantalla, el equipo de Diseño UX investiga cómo piensan y se comportan los usuarios reales. Su trabajo es hacer que una tarea compleja se sienta natural y evitar pasos innecesarios. Si un botón confunde a media clase o un formulario cansa, UX lo detecta con pruebas rápidas antes de gastar tiempo programando.",
                  "highlight": "hacer que una tarea compleja se sienta natural",
                  "glossary": [
                    { "term": "UX", "definition": "Experiencia de usuario: qué tan fácil y agradable es usar una app." }
                  ]
                },
                {
                  "cardIndex": 2,
                  "title": "Producto: elegir qué hacer primero",
                  "body": "Siempre existen veinte ideas buenas pero solo tiempo para construir tres. El Product Manager ayuda a priorizar escuchando tanto a los usuarios como a los objetivos del negocio. Su pregunta favorita es qué función entrega más valor hoy con el menor esfuerzo posible, evitando que el equipo trabaje meses en algo que casi nadie usará.",
                  "highlight": "qué función entrega más valor hoy",
                  "glossary": [
                    { "term": "Product Manager", "definition": "Rol que prioriza qué funciones construir y alinea al equipo con metas claras." }
                  ]
                },
                {
                  "cardIndex": 3,
                  "title": "QA: atrapar fallos antes que todos",
                  "body": "Las personas de QA o control de calidad tienen una misión clave: probar la app como lo haría un usuario impaciente para descubrir errores antes del lanzamiento real. Verifican diferentes celulares, conexiones lentas y casos extraños. Lejos de frenar al equipo, protegen la reputación del producto y ayudan a que cada actualización salga mucho más estable.",
                  "highlight": "descubrir errores antes del lanzamiento",
                  "glossary": [
                    { "term": "QA", "definition": "Control de calidad: pruebas pensadas para encontrar fallos antes de publicar." }
                  ]
                }
              ],
              "dynamic": {
                "type": "CONCEPT_MATCH",
                "prompt": "Identifica qué rol suele hacer cada pregunta en una reunión.",
                "sourceCardIndexes": [1, 2, 3],
                "pairs": [
                  { "id": "r1", "left": "¿Se entiende este botón sin explicación?", "right": "Diseño UX" },
                  { "id": "r2", "left": "¿Qué función aporta más valor esta semana?", "right": "Product Manager" },
                  { "id": "r3", "left": "¿Cómo logro que esta pantalla falle hoy?", "right": "QA" }
                ],
                "successFeedback": "¡Muy bien! Crear software es un deporte de equipo con miradas distintas."
              }
            },
            {
              "blockIndex": 2,
              "cards": [
                {
                  "cardIndex": 4,
                  "title": "Elegir entre velocidad y calidad",
                  "body": "En proyectos reales casi nunca se tiene tiempo infinito. A veces toca decidir si lanzar una versión sencilla esta semana o esperar un mes para agregar todo. A ese equilibrio se le llama trade-off. Un buen ingeniero explica claramente qué se gana y qué riesgo se asume con cada camino para que el equipo decida informado.",
                  "highlight": "qué se gana y qué riesgo se asume",
                  "glossary": [
                    { "term": "trade-off", "definition": "Equilibrio en el que ganas una ventaja cediendo un poco en otra cosa." }
                  ]
                },
                {
                  "cardIndex": 5,
                  "title": "Traducir lo técnico a simple",
                  "body": "Una habilidad muy valorada es conversar con personas que no saben programar nada: médicos, profesores, gerentes o clientes. Si hablas lleno de siglas complicadas, nadie entiende el problema real y se toman malas decisiones. Explicar un fallo técnico usando ejemplos cotidianos genera confianza inmediata y te abre puertas para liderar proyectos cada vez más grandes.",
                  "highlight": "Explicar un fallo técnico usando ejemplos cotidianos",
                  "glossary": []
                },
                {
                  "cardIndex": 6,
                  "title": "Dar y recibir crítica constructiva",
                  "body": "Cuando tu solución recibe observaciones en una reunión técnica, no es un ataque personal hacia ti. El objetivo común es que el producto final funcione mejor para miles de personas. Aprender a escuchar sugerencias, argumentar tus ideas con datos claros y ceder cuando otra propuesta es más simple marca una diferencia enorme en cualquier equipo tecnológico.",
                  "highlight": "argumentar tus ideas con datos",
                  "glossary": []
                }
              ],
              "dynamic": {
                "type": "MINI_DIALOGUE",
                "prompt": "¿Cómo responderías si piden lanzar hoy una función crítica sin probar?",
                "sourceCardIndexes": [4, 5, 6],
                "speakerRole": "Líder de producto",
                "speakerMessage": "Salgamos hoy sin probar los pagos porque mañana empieza la campaña.",
                "options": [
                  {
                    "id": "a",
                    "label": "Aceptar sin decir nada para evitar discutir.",
                    "tone": "passive",
                    "feedback": "Callar un riesgo en pagos puede causar pérdidas reales y reclamos al equipo."
                  },
                  {
                    "id": "b",
                    "label": "Explicar el riesgo en simple y proponer una prueba rápida hoy antes de salir.",
                    "tone": "assertive",
                    "feedback": "¡Excelente criterio! Comunicas el trade-off con calma y ofreces una salida viable."
                  },
                  {
                    "id": "c",
                    "label": "Responder que es imposible sin ofrecer ninguna alternativa.",
                    "tone": "rigid",
                    "feedback": "En equipo siempre suma explicar el motivo y proponer un plan intermedio."
                  }
                ]
              }
            }
          ],
          "closure": {
            "prompt": "¿Cómo te sentirías negociando plazos y explicando un problema técnico en palabras simples a alguien que no programa?",
            "placeholder": "Escribe con honestidad si te motivaría o te costaría...",
            "maxChars": 400
          }
        }$ep4$::jsonb
    )
    ON CONFLICT (workshop_id, episode_number) DO NOTHING;

    -- Episodio 5: Cuando algo se rompe en vivo (MYTH_VS_REALITY + RESOURCE_ALLOCATION)
    INSERT INTO workshop_episodes (id, workshop_id, episode_number, episode_type, title, teaser, content_json)
    VALUES (
        '10000000-0000-4000-8000-000000000105',
        v_workshop_id,
        5,
        'CONTENT',
        'Cuando algo se rompe en vivo',
        'Descubre por qué los fallos pasan hasta en empresas gigantes y cómo reaccionar con cabeza fría.',
        $ep5${
          "schemaVersion": "1.0",
          "blocks": [
            {
              "blockIndex": 1,
              "cards": [
                {
                  "cardIndex": 1,
                  "title": "Por qué existen los bugs",
                  "body": "Un bug es un comportamiento inesperado dentro de un programa: un botón que no responde, un total mal calculado o una pantalla en blanco. No ocurre únicamente en equipos principiantes; incluso empresas muy grandes como Google, WhatsApp o Netflix sufren fallos temporales porque sus sistemas cambian cada día y combinan miles de piezas conectadas entre sí.",
                  "highlight": "incluso empresas enormes sufren fallos temporales",
                  "glossary": [
                    { "term": "bug", "definition": "Error en un programa que hace que no se comporte como debería." }
                  ]
                },
                {
                  "cardIndex": 2,
                  "title": "Pruebas automáticas como red",
                  "body": "Revisar toda una app a mano cada vez que cambias una sola línea sería eterno. Por eso los equipos escriben pruebas automáticas: pequeños programas que revisan en segundos si las funciones clave siguen respondiendo correctamente. No reemplazan el ojo humano, pero atrapan descuidos repetitivos y te dan mucha seguridad al mejorar partes antiguas del sistema.",
                  "highlight": "revisan en segundos si las funciones clave siguen respondiendo",
                  "glossary": []
                },
                {
                  "cardIndex": 3,
                  "title": "Perfecto puede ser enemigo de útil",
                  "body": "Esperar a tener cero errores posibles antes de mostrar un proyecto real casi nunca funciona. En ingeniería moderna se busca un nivel alto de calidad en lo verdaderamente crítico, como pagos o privacidad, mientras las mejoras menores se pulen paso a paso con ayuda de quienes realmente usan la app cada día en situaciones concretas.",
                  "highlight": "un nivel alto de calidad en lo crítico",
                  "glossary": []
                }
              ],
              "dynamic": {
                "type": "MYTH_VS_REALITY",
                "prompt": "Separa mito y realidad sobre errores y pruebas en software.",
                "sourceCardIndexes": [1, 2, 3],
                "items": [
                  {
                    "statement": "Si una app falla en vivo, significa que su equipo es malo.",
                    "isReal": false,
                    "explanation": "Hasta los gigantes tecnológicos tienen incidentes por la complejidad del software."
                  },
                  {
                    "statement": "Las pruebas automáticas revisan funciones clave en segundos.",
                    "isReal": true,
                    "explanation": "Actúan como una red rápida para atrapar errores al hacer cambios nuevos."
                  },
                  {
                    "statement": "Todas las pantallas exigen la misma perfección antes de probar con usuarios.",
                    "isReal": false,
                    "explanation": "Lo crítico (pagos, privacidad) se blinda; lo secundario se mejora iterando."
                  }
                ]
              }
            },
            {
              "blockIndex": 2,
              "cards": [
                {
                  "cardIndex": 4,
                  "title": "Mantener la calma en incidentes",
                  "body": "Cuando un servicio real se cae en horario pico, lo primero no es buscar culpables sino proteger a las personas afectadas. El equipo evalúa a cuántos usuarios impacta, avisa con transparencia qué ocurre y divide tareas: unos revisan la causa técnica mientras otros comunican avances cortos hasta restablecer el servicio por completo y con orden.",
                  "highlight": "lo primero no es buscar culpables",
                  "glossary": []
                },
                {
                  "cardIndex": 5,
                  "title": "Elegir cómo repartir tu energía",
                  "body": "Antes de un lanzamiento importante siempre falta tiempo para hacerlo todo. Un equipo decide conscientemente cuánta energía invertir en nuevas funciones, cuánta en pruebas y estabilidad y cuánta en pulir el diseño visual. No existe una fórmula única para todos los casos; depende de si tu prioridad es impresionar, crecer rápido o garantizar cero caídas.",
                  "highlight": "decide conscientemente cuánta energía invertir",
                  "glossary": []
                },
                {
                  "cardIndex": 6,
                  "title": "Aprender después del susto",
                  "body": "Una vez resuelto el fallo, los buenos equipos hacen una reunión breve llamada post-mortem sin señalar a nadie. Escriben qué ocurrió, por qué las alertas no lo detectaron antes y qué mejora concreta evitará que vuelva a pasar. Así un problema incómodo termina convirtiéndose en un sistema mucho más sólido para todo el equipo futuro.",
                  "highlight": "una reunión breve sin señalar a nadie",
                  "glossary": [
                    { "term": "post-mortem", "definition": "Análisis en equipo tras un fallo para aprender y prevenir que se repita." }
                  ]
                }
              ],
              "dynamic": {
                "type": "RESOURCE_ALLOCATION",
                "prompt": "Tienes 100 puntos de energía una semana antes del lanzamiento. ¿Cómo los repartes?",
                "sourceCardIndexes": [4, 5, 6],
                "categories": [
                  { "id": "features", "label": "Funciones nuevas", "defaultValue": 34 },
                  { "id": "testing", "label": "Pruebas y estabilidad", "defaultValue": 33 },
                  { "id": "design", "label": "Diseño visual", "defaultValue": 33 }
                ],
                "feedbackRules": [
                  { "dominantId": "testing", "message": "Priorizas la confiabilidad: una mentalidad clave para backend, infraestructura o calidad." },
                  { "dominantId": "features", "message": "Te mueve lanzar valor rápido y probar ideas nuevas con usuarios reales." },
                  { "dominantId": "design", "message": "Cuidas cómo se siente el producto: gran señal para frontend o experiencia de usuario." }
                ]
              }
            }
          ],
          "closure": {
            "prompt": "Cuando algo te sale mal o tiene un error difícil de encontrar, ¿te da ganas de investigar hasta resolverlo o te frustra rápido?",
            "placeholder": "Cuéntame cómo sueles reaccionar ante los problemas difíciles...",
            "maxChars": 400
          }
        }$ep5$::jsonb
    )
    ON CONFLICT (workshop_id, episode_number) DO NOTHING;

    -- Episodio 6: Primer ciclo y futuro con IA en Peru (SPOT_THE_FLAW + MINI_DIALOGUE)
    INSERT INTO workshop_episodes (id, workshop_id, episode_number, episode_type, title, teaser, content_json)
    VALUES (
        '10000000-0000-4000-8000-000000000106',
        v_workshop_id,
        6,
        'CONTENT',
        'Primer ciclo y futuro con IA en Perú',
        'Mira qué esperar al empezar en Perú, qué ramas existen y por qué la IA no reemplaza a quien sabe pensar.',
        $ep6${
          "schemaVersion": "1.0",
          "blocks": [
            {
              "blockIndex": 1,
              "cards": [
                {
                  "cardIndex": 1,
                  "title": "Los primeros ciclos sin filtro",
                  "body": "En universidades e institutos del Perú, los primeros ciclos combinan lógica, matemática, fundamentos de programación y proyectos en grupo. Al inicio es totalmente normal trabarse con un ejercicio que no compila y pensar que todos avanzan más rápido. La constancia de practicar un poco cada semana importa mucho más que llegar sabiendo programar desde antes.",
                  "highlight": "La constancia importa mucho más que llegar sabiendo",
                  "glossary": []
                },
                {
                  "cardIndex": 2,
                  "title": "Software, Sistemas y Computación",
                  "body": "Aunque suelen confundirse, no ponen el mismo foco. Ingeniería de Software se concentra en construir y mantener productos digitales de principio a fin. Ingeniería de Sistemas mira más la integración con procesos y negocio de una empresa. Ciencias de la Computación profundiza en la teoría, los algoritmos complejos y la creación de nueva tecnología base.",
                  "highlight": "no ponen el mismo foco",
                  "glossary": []
                },
                {
                  "cardIndex": 3,
                  "title": "Más allá de un solo lenguaje",
                  "body": "Los lenguajes y herramientas de moda cambian cada pocos años. Apostar toda tu carrera a memorizar un único lenguaje es como aprender a usar solo una marca de martillo. Cuando comprendes fundamentos sólidos —lógica, diseño limpio, trabajo con datos y buenas prácticas— puedes adaptarte con rapidez a cualquier tecnología nueva que aparezca en el mercado.",
                  "highlight": "comprendes fundamentos sólidos",
                  "glossary": []
                }
              ],
              "dynamic": {
                "type": "SPOT_THE_FLAW",
                "prompt": "Un estudiante arma su plan para empezar en la carrera. Toca la idea que tiene el error.",
                "sourceCardIndexes": [1, 2, 3],
                "options": [
                  { "id": "a", "label": "Practicar lógica y proyectos pequeños cada semana desde cero" },
                  { "id": "b", "label": "Memorizar solo un lenguaje de moda e ignorar los fundamentos" },
                  { "id": "c", "label": "Comparar la malla de Software, Sistemas y Computación antes de postular" }
                ],
                "correctOptionId": "b",
                "explanation": "Las herramientas cambian rápido; los fundamentos sólidos te permiten aprender cualquier lenguaje nuevo."
              }
            },
            {
              "blockIndex": 2,
              "cards": [
                {
                  "cardIndex": 4,
                  "title": "La IA como copiloto, no magia",
                  "body": "Hoy las herramientas de inteligencia artificial escriben fragmentos de código en segundos, pero también inventan errores sutiles o soluciones inseguras. Por eso no reemplazan a quien entiende el problema, revisa con criterio y valida la seguridad. Sí dejan atrás a quien solo copia y pega sin comprender qué está poniendo en producción ni por qué funciona.",
                  "highlight": "no reemplazan a quien entiende el problema",
                  "glossary": []
                },
                {
                  "cardIndex": 5,
                  "title": "Un abanico enorme de ramas",
                  "body": "Estudiar esta carrera no te encierra en un solo tipo de trabajo para siempre. Puedes especializarte en aplicaciones web y móviles, inteligencia artificial, ciberseguridad, desarrollo de videojuegos, arquitectura en la nube o ingeniería de datos. Incluso dentro de Perú puedes trabajar en banca, startups, educación, salud o colaborar de forma remota con equipos de otros países.",
                  "highlight": "no te encierra en un solo tipo de trabajo",
                  "glossary": []
                },
                {
                  "cardIndex": 6,
                  "title": "Cómo probar hoy sin gastar nada",
                  "body": "No necesitas esperar a ingresar a una universidad para saber si esto te gusta. Puedes resolver retos cortos de lógica, explorar cómo se arma una página sencilla o preguntar a un mentor real cómo es su semana laboral. Probar con proyectos chicos te da información concreta para elegir con mucha más seguridad y menos presión.",
                  "highlight": "Probar con proyectos chicos",
                  "glossary": []
                }
              ],
              "dynamic": {
                "type": "MINI_DIALOGUE",
                "prompt": "Un familiar te dice una frase muy común. ¿Qué respuesta refleja mejor lo que viste?",
                "sourceCardIndexes": [4, 5, 6],
                "speakerRole": "Tío preocupado",
                "speakerMessage": "Para qué estudiar software si la IA ya programa todo sola.",
                "options": [
                  {
                    "id": "a",
                    "label": "Es cierto, mejor ni reviso esa carrera porque desaparecerá mañana.",
                    "tone": "passive",
                    "feedback": "La IA acelera tareas repetitivas, pero no reemplaza criterio, diseño ni validación."
                  },
                  {
                    "id": "b",
                    "label": "La IA ayuda como copiloto, pero alguien debe diseñar, revisar seguridad y entender el negocio.",
                    "tone": "assertive",
                    "feedback": "¡Exacto! Hoy saber dirigir y verificar soluciones con IA multiplica el valor del ingeniero."
                  },
                  {
                    "id": "c",
                    "label": "La IA nunca va a servir para nada en tecnología.",
                    "tone": "rigid",
                    "feedback": "Negarla no ayuda: los profesionales ya la usan a diario como herramienta de apoyo."
                  }
                ]
              }
            }
          ],
          "closure": {
            "prompt": "De todo lo que viste sobre los primeros ciclos, el futuro con IA y las ramas, ¿qué te motiva más y qué duda te queda todavía?",
            "placeholder": "Escribe lo que más te entusiasmó o tu duda principal...",
            "maxChars": 400
          }
        }$ep6$::jsonb
    )
    ON CONFLICT (workshop_id, episode_number) DO NOTHING;

    -- Episodio 7: Mini-Reto Practico (CHALLENGE + selfCheckCriteria para modo gratuito)
    INSERT INTO workshop_episodes (id, workshop_id, episode_number, episode_type, title, teaser, content_json)
    VALUES (
        '10000000-0000-4000-8000-000000000107',
        v_workshop_id,
        7,
        'CHALLENGE',
        'Tu Mini-Reto Práctico',
        'Resuelve un caso real de tu colegio usando todo lo que descubriste en los episodios anteriores.',
        $ep7${
          "schemaVersion": "1.0",
          "scenarioCards": [
            {
              "cardIndex": 1,
              "title": "El caos del comedor en el recreo",
              "body": "En tu colegio hay filas de veinte minutos cada recreo para pedir el menú del día. La dirección te pide diseñar una primera versión sencilla de una app para reservar almuerzos desde el celular y te da solo dos semanas para probarla con un grado piloto antes de decidir si la usan todos los salones.",
              "highlight": "solo dos semanas para probarla con un grado piloto"
            }
          ],
          "prompt": "Responde con tus palabras (3 a 5 líneas, escrito o por voz) cómo abordarías esta primera versión:",
          "guideQuestions": [
            "¿Cuáles son las 3 funciones mínimas con las que arrancarías?",
            "¿Qué fallo o caso raro podría pasar el primer día y cómo lo evitarías?",
            "¿A quién más del colegio consultarías antes de empezar a programar?"
          ],
          "minChars": 30,
          "maxChars": 600,
          "selfCheckCriteria": [
            "Priorizaste 2 o 3 funciones simples para lanzar en dos semanas en vez de querer construir todo de golpe.",
            "Anticipaste al menos un caso real que podría fallar (ej. falta de señal, menú agotado, pedidos duplicados) y cómo prevenirlo.",
            "Mencionaste consultar a personas clave antes de programar (ej. cocina, alumnos, quiosco o dirección)."
          ],
          "availableSpecializations": [
            "Ciberseguridad",
            "Inteligencia Artificial",
            "Desarrollo Mobile y Web",
            "Ingeniería de Datos",
            "Videojuegos y Gráficos"
          ]
        }$ep7$::jsonb
    )
    ON CONFLICT (workshop_id, episode_number) DO NOTHING;

    -- Episodio 8: Termometro Vocacional (THERMOMETER)
    INSERT INTO workshop_episodes (id, workshop_id, episode_number, episode_type, title, teaser, content_json)
    VALUES (
        '10000000-0000-4000-8000-000000000108',
        v_workshop_id,
        8,
        'THERMOMETER',
        'Termómetro Vocacional',
        'Cierra tu recorrido midiendo qué tanto conectaste con esta carrera y desbloquea tus siguientes pasos.',
        $ep8${
          "schemaVersion": "1.0",
          "intro": "No hay respuestas correctas ni incorrectas. Responde según cómo te sentiste probando esta carrera:",
          "sliders": [
            {
              "id": "enjoyment",
              "label": "¿Qué tanto disfrutaste resolver las dinámicas y el mini-reto?",
              "minLabel": "Poco",
              "maxLabel": "Muchísimo"
            },
            {
              "id": "selfEfficacy",
              "label": "¿Te sentiste capaz de entender esta forma de pensar?",
              "minLabel": "Me costó mucho",
              "maxLabel": "Me sentí capaz"
            },
            {
              "id": "interest",
              "label": "¿Te ves aprendiendo más sobre esta carrera este año?",
              "minLabel": "Por ahora no",
              "maxLabel": "Sí, totalmente"
            }
          ],
          "verdicts": {
            "HIGH": "¡Conexión alta! Disfrutaste el enfoque de Ingeniería de Software. Ya tienes luz verde para explorar sus especializaciones o probar una misión RPG y conversar con un Mentor IA.",
            "MEDIUM": "¡Buen descubrimiento! Hay partes que te llamaron la atención y otras que puedes validar mejor. Prueba una especialización o conversa con el Mentor IA para despejar dudas reales.",
            "LOW": "¡Gran hallazgo! Descartar o pausar una carrera después de probarla de verdad te ahorra tiempo y presión. Sigamos explorando otros talleres que encajen más contigo."
          }
        }$ep8$::jsonb
    )
    ON CONFLICT (workshop_id, episode_number) DO NOTHING;
END $$;

--rollback DELETE FROM workshop_episodes WHERE workshop_id = '10000000-0000-4000-8000-000000000001';
--rollback DELETE FROM career_workshops WHERE id = '10000000-0000-4000-8000-000000000001';
