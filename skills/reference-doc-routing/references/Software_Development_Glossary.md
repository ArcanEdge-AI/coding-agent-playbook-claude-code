# Software Development Glossary

**Claude Code edition · 807 terms · December 17, 2026**

Use Ctrl+F or Command+F to look up a term or acronym. The first section explains common tools. Sections 2 through 16 cover development concepts, and section 17 compares terms that people often confuse.

## 1. Technology stack and development tools

A technology stack is the set of tools and services a team uses to build and run software. The same task can involve several parts of the stack. Here’s how they work together when someone books an appointment.

| Part of the stack | What it does in a booking app |
|---|---|
| User interface | Shows available times and lets the customer pick one. |
| Application logic | Checks the booking rules and decides whether the customer can reserve that time. |
| Database | Stores the reservation and enforces a rule that prevents two bookings for the same slot. |
| Integration | Sends the customer a confirmation through an email service. |
| Automated tests | Check that only one reservation succeeds when two customers request the same slot at once. |
| Hosting | Runs the application and makes it available to customers. |

The tools below are examples. Each project can use a different combination.

### 1.1 Core languages, web frameworks and development tools

- **Technology stack (tech stack):** The collection of languages, tools, platforms, and services used to build and run an application.
- **HTML (HyperText Markup Language):** Defines the content and structure of a web page, such as headings, images, forms, and buttons.
- **CSS (Cascading Style Sheets):** Controls how web content looks, including colors, fonts, spacing, and layout.
- **JavaScript (JS):** The programming language that makes web pages interactive and can also run outside the browser.
- **TypeScript (TS):** JavaScript with additional checks that help catch incorrect data types and programming mistakes before the application runs.
- **React:** A JavaScript library for building interfaces from reusable pieces called components.
- **Next.js:** A framework built around React that provides routing, server-side features, rendering options, and application build tools.
- **Next.js App Router:** Next.js's file-based system for organizing pages, layouts, and server endpoints.
- **Node.js:** An environment that runs JavaScript outside a web browser, commonly used to build servers and development tools.
- **npm (Node Package Manager):** A tool and package ecosystem for installing reusable JavaScript code and running project commands.
- **Vite:** A development and build tool that starts a fast local web server and prepares frontend code for deployment.
- **React Router:** A library that links URLs to screens in React applications.
- **Tailwind CSS:** A styling framework that uses small, reusable CSS classes to build layouts and visual styles directly in markup.
- **shadcn/ui:** A collection of customizable interface components whose source code developers add to their own projects.
- **Radix UI:** Low-level interface components that handle interaction patterns, such as dialogs and menus, with accessibility in mind.
- **TanStack Query (React Query):** A library that handles fetching, caching, refreshing, and tracking data obtained from servers.
- **Zod:** A TypeScript-friendly library that verifies whether data has the expected shape and values.
- **Lucide:** A reusable collection of icons for interfaces.
- **React Hook Form:** A library for managing forms and tracking input values, validation errors, and submissions.
- **PostCSS:** A tool that processes CSS using configurable plugins.
- **Webpack:** A tool that combines application files and dependencies into packages a browser can use.
- **ESLint:** A tool that identifies suspicious code, common mistakes, and violations of agreed coding rules.
- **Prettier:** A tool that automatically formats code to keep its appearance consistent.
- **Dependency-cruiser:** A tool that checks how files depend on each other and can enforce architecture boundaries.
- **Git:** A version control system that records changes to files and lets developers work on changes independently.
- **GitHub:** A service for hosting Git repositories, reviewing changes, tracking work, and automating development workflows.
- **GitHub Actions:** GitHub's automation service for running tests, builds, security checks, and deployments.

### 1.2 Data, hosting and integrations

- **Supabase:** A backend platform built around PostgreSQL that provides database access, authentication, storage, and other backend services.
- **PostgreSQL (Postgres):** A relational database that stores structured data in tables and supports powerful queries and integrity rules.
- **SQL (Structured Query Language):** A language used to read and change data in relational databases.
- **Supabase Auth:** Supabase's service for signing users in and managing their identities and sessions.
- **RLS (Row-Level Security):** Database rules that decide which individual records a user may read or change.
- **Supabase Storage:** A service for storing and retrieving files such as images, documents, and recordings.
- **Supabase Realtime:** A service that can send live database changes or application messages to connected clients.
- **Supabase Edge Functions:** Small server-side programs deployed through Supabase that can perform work such as processing requests and calling external services.
- **SQLite:** A lightweight relational database that stores data in a local file rather than requiring a separate database server.
- **Firebase:** Google's collection of services for building, hosting, and operating applications.
- **Firebase Hosting:** A service for delivering website files over the internet.
- **Firebase App Hosting:** A managed service for building and running full-stack web applications, including supported server-side frameworks.
- **Docker:** A tool for packaging applications and their required runtime into portable, isolated environments called containers.
- **AWS (Amazon Web Services):** Amazon's cloud platform for computing, databases, storage, networking, and other infrastructure.
- **Wix Headless:** Wix backend and business features used through APIs or SDKs while the website interface is built separately.
- **Claude API:** Anthropic's service that allows applications to send requests to Claude models and use their responses programmatically.
- **RevenueCat:** A service that helps applications manage subscription purchases, subscription status, and access to paid features across supported platforms.
- **Resend:** An email delivery service that applications can use to send messages automatically.
- **Groq:** A hosted AI inference service that offers access to supported models, including models for audio transcription.

### 1.3 Mobile, desktop and specialized interfaces

- **Flutter:** A toolkit for building applications for multiple operating systems from a shared codebase.
- **Dart:** The programming language used by Flutter.
- **Puro:** A tool for installing and managing Flutter SDK versions.
- **Electron:** A framework for building desktop applications using web technologies, Chromium, and Node.js.
- **Chromium:** The open-source browser engine project underlying Chrome, Electron, and several other browsers.
- **electron-builder:** A tool that packages Electron applications into installers and distributable desktop builds.
- **IPC (Inter-Process Communication):** A way for separate running parts of a program to exchange messages, such as Electron's interface and background process.
- **Chrome extension:** An installable program that adds capabilities to the Chrome browser.
- **Manifest V3 (MV3):** Chrome's extension platform specification governing extension behavior, permissions, and background execution.
- **Three.js:** A JavaScript library for creating interactive 3D graphics in a browser.
- **GSAP (GreenSock Animation Platform):** A JavaScript library for creating and coordinating animations.
- **PowerShell:** A command-line shell and scripting language commonly used to automate Windows and other systems.

### 1.4 Testing and agent-assisted development tools

- **Vitest:** A test-running framework for JavaScript and TypeScript projects.
- **Playwright:** A tool that automates real browser interactions to test how a web application behaves.
- **Testing Library:** A family of testing tools that encourages checking interfaces the way users interact with them.
- **axe:** An automated tool for identifying many common accessibility problems in web interfaces.
- **CodeQL:** A code analysis tool that searches for programming patterns associated with security weaknesses and other defects.
- **Claude Code:** Anthropic's AI coding agent that can assist with software development, including reading code, making changes, and running tools and tests.
- **GitNexus:** A codebase knowledge-graph tool used to analyze relationships and dependencies within repositories.
- **MCP (Model Context Protocol):** A standard interface through which AI applications can connect to compatible tools and information sources.
- **CLAUDE.md:** An instruction file that Claude Code reads into context to guide a user's or project's conventions, commands, and working rules.

## 2. Software development fundamentals

- **Software:** Instructions and data that make a computer perform tasks.
- **Application (app):** Software designed to help users accomplish a particular task.
- **Platform:** A system that provides capabilities on which users, developers, or other products can operate.
- **Source code:** The human-readable instructions that developers write to create software.
- **Codebase:** All the source code and related project files that make up a software system.
- **Programming language:** A formal language for expressing instructions that computers can execute.
- **Syntax:** The rules governing how code must be written for the language to understand it.
- **Semantics:** What a valid piece of code actually means or does.
- **Compiler:** A tool that translates source code into another form, often machine code or executable instructions.
- **Interpreter:** A program that executes instructions from another language, often at runtime.
- **Runtime:** The environment and period in which software actually executes.
- **Framework:** A structured foundation that supplies conventions and tools for building software.
- **Library:** Reusable code that developers call when they need its capabilities.
- **Dependency:** Another piece of software that a project needs in order to work or build.
- **Third-party dependency:** Reusable code maintained outside the project itself.
- **Package:** A distributable collection of code and related metadata.
- **Package manager:** A tool that installs, updates, and manages software packages.
- **SDK (Software Development Kit):** A collection of tools, libraries, and documentation for building software around a platform or service.
- **API (Application Programming Interface):** A defined way for software components or separate applications to communicate.
- **CLI (Command-Line Interface):** A text-based way to interact with a program by typing commands.
- **GUI (Graphical User Interface):** A visual interface that uses elements such as windows, icons, and buttons.
- **IDE (Integrated Development Environment):** A development application combining a code editor with tools for running, debugging, and managing code.
- **Terminal:** An interface for entering text commands and viewing their output.
- **Shell:** The program that interprets commands entered in a terminal or script.
- **Script:** A program commonly used to automate a task or a series of commands.
- **Configuration:** Settings that control how software behaves without necessarily changing its core code.
- **Build:** The process of preparing source code and assets into a runnable or deployable form, or the resulting output.
- **Artifact:** An output produced by a build or workflow, such as an installer, test report, or deployment package.
- **Executable:** A file containing instructions that an operating system can run.
- **Open source:** Software whose license permits people to access, use, modify, and redistribute its source code under stated conditions.
- **Proprietary software:** Software controlled by its owner under restrictions on use, access, or modification.
- **Software license:** Terms that specify how code or software may be used, copied, and distributed.
- **Technical specification:** A document describing how software should be implemented or behave.
- **Documentation:** Written information explaining how software works, is built, or is used.
- **Boilerplate:** Standard setup code that appears repeatedly across projects.
- **Scaffolding:** The initial file structure and starter code used to establish a project.
- **Abstraction:** Hiding unnecessary implementation details behind a simpler interface.

## 3. Programming concepts

- **Variable:** A named place for storing a value that code can use.
- **Constant:** A name declared so that it cannot be reassigned in a particular context.
- **Data type:** A classification that determines what kind of value data represents and what operations can be performed on it.
- **String:** A piece of text.
- **Integer:** A whole number.
- **Float (floating-point number):** A number representation that supports fractions but can introduce rounding differences.
- **Boolean:** A true-or-false value.
- **Null:** A value representing an intentional absence of data.
- **Undefined:** In JavaScript, a value indicating that no value has been assigned or returned.
- **Array:** An ordered collection of values.
- **Object:** A collection of named properties, often used to represent a real-world entity.
- **Map:** A collection of key-value pairs that lets code retrieve a value using its key.
- **Set:** A collection designed to contain unique values.
- **Function:** A reusable block of code that performs a task and may return a result.
- **Parameter:** A named input that a function expects to receive.
- **Argument:** The actual value passed into a function.
- **Return value:** The result a function sends back to its caller.
- **Class:** A blueprint for creating objects with shared structure and behavior.
- **Instance:** A particular object created from a class.
- **Method:** A function associated with an object or class.
- **Property:** A named value associated with an object.
- **Interface (programming):** A definition of the capabilities or structure that other code is expected to provide.
- **Type:** A description of the shape and allowed kind of data.
- **Enum (enumeration):** A defined collection of named values, often used for categories or statuses.
- **Generic:** A way to write reusable code that works with multiple types while retaining type checks.
- **Module:** A separate unit of code that groups related functionality.
- **Import / export:** Ways to make code available between modules.
- **Conditional:** An instruction that chooses what to do based on a condition.
- **Loop:** A way to repeat instructions.
- **Recursion:** A technique where a function calls itself to solve smaller versions of a problem.
- **Algorithm:** A defined series of steps used to solve a problem.
- **Data structure:** A way of organizing information so it can be stored and used efficiently.
- **Scope (programming):** The part of a program where a name or value can be accessed.
- **Closure:** A function that retains access to variables from the surrounding context where it was created.
- **Callback:** A function passed to other code so that it can be called when needed.
- **Promise:** A JavaScript object representing an operation that may finish later with a result or an error.
- **Async/await:** Syntax that allows code to work with asynchronous results in a more readable sequence.
- **Synchronous:** Work that proceeds in order, waiting until the current operation finishes.
- **Asynchronous:** Work that can begin and finish later without blocking the current flow in the same way.
- **Exception:** A signal indicating an exceptional situation or failure that code may need to handle.
- **Error handling:** How software detects, reports, and responds to problems.
- **Stack trace:** A report showing the sequence of function calls leading to an error.
- **Side effect:** A change beyond returning a value, such as writing a file, sending an email, or updating a database.
- **Pure function:** A function that gives the same result for the same inputs and has no externally visible side effects.
- **Immutability:** Treating existing data as unchanged and creating a new value when an update is needed.
- **Serialization:** Converting information into a format that can be stored or transmitted.
- **Deserialization:** Reconstructing usable data from a stored or transmitted format.
- **Regular expression (regex):** A pattern used to search for or match text.
- **Timestamp:** A recorded date and time for an event.
- **UTC (Coordinated Universal Time):** A common time reference used to store and compare times consistently worldwide.
- **UUID (Universally Unique Identifier):** A standardized identifier designed to be highly unlikely to collide with another identifier.
- **Big O notation:** A way to describe how the work or memory needed by an algorithm grows as input size increases.

## 4. Web development and frontend

- **Frontend:** The part of an application that users see and interact with.
- **Backend:** The part that handles data, business rules, authentication, and other behind-the-scenes work.
- **Full-stack development:** Developing both the frontend and backend of an application.
- **Client:** The device or software making a request to another system.
- **Server:** A computer or program that responds to requests and provides services.
- **Browser:** Software used to access and interact with websites.
- **DOM (Document Object Model):** The browser's structured representation of a web page that programs can read or change.
- **Component:** A reusable piece of an interface, such as a button, form, or navigation menu.
- **Props:** Inputs passed into a React component by another component.
- **State:** Information that represents the current condition of an application or interface.
- **State management:** The organization of how application state is stored, changed, and shared.
- **Hook:** A React function pattern for using state or other React features inside components and custom hooks.
- **Render:** The process of producing or updating what users see on screen.
- **Re-render:** Updating the displayed output when the underlying inputs or state change.
- **JSX / TSX:** Syntax used with JavaScript or TypeScript to describe interfaces in React-style markup.
- **Routing:** Connecting a URL or navigation action to the appropriate screen or handler.
- **Route parameter:** A value embedded in a URL path that identifies a particular resource.
- **Query parameter:** An optional value in a URL used for information such as filters or search terms.
- **SPA (Single-Page Application):** A web application that updates its interface without requiring a full page reload for most navigation.
- **CSR (Client-Side Rendering):** Generating a page's interface in the user's browser.
- **SSR (Server-Side Rendering):** Generating a page's HTML on the server before sending it to the browser.
- **SSG (Static Site Generation):** Producing HTML ahead of requests so it can be served as ready-made files.
- **Hydration:** Connecting browser-side application behavior to HTML already generated elsewhere.
- **React Server Component:** A React component evaluated on the server whose rendered result can be sent to the client.
- **Client component:** In frameworks such as Next.js, a component allowed to use client-side features such as event handlers and browser state.
- **Event handler:** Code that runs in response to an action such as clicking a button.
- **Responsive design:** Designing interfaces to work at different screen sizes and layouts.
- **Breakpoint:** A screen-width or other condition at which the layout or styling changes.
- **CSS Grid:** A CSS layout system for arranging content in rows and columns.
- **Flexbox:** A CSS layout system for aligning and distributing elements along a row or column.
- **Design system:** A shared set of interface rules, styles, and components that makes the product consistent.
- **Design token:** A named design value, such as a color or spacing amount, used across interfaces.
- **Theme:** A coordinated set of visual settings, such as light or dark colors.
- **Form validation:** Checking that users enter acceptable and complete information before processing it.
- **Modal:** An interface overlay requiring attention before the user continues with the underlying screen.
- **Toast:** A brief notification that appears temporarily to report a result or status.
- **Tooltip:** Short contextual help shown near an interface element.
- **Loading state:** A visible indication that work or data retrieval is in progress.
- **Empty state:** An interface shown when there is no content to display.
- **Error state:** A view explaining why an action or display could not complete and what can happen next.
- **Optimistic update:** Showing an expected change immediately, then reconciling it with the actual server result.
- **Lazy loading:** Waiting to load content until it is needed instead of loading everything initially.
- **Code splitting:** Dividing application code into smaller bundles that can load separately.
- **Bundle:** A group of prepared code and assets delivered together.
- **Minification:** Removing unnecessary characters from code to reduce file size without changing its intended behavior.
- **Tree shaking:** Removing code determined to be unused from a production bundle.
- **HMR (Hot Module Replacement):** Updating parts of an application during development without restarting the entire page.
- **PWA (Progressive Web App):** A web application using selected browser capabilities to provide app-like behavior, potentially including installation and offline features.
- **Service worker:** A browser-managed background script that can handle eligible requests, caching, and certain events independently of a page.
- **Local storage:** Browser storage that persists small amounts of information for a website across visits.
- **IndexedDB:** A browser database for storing larger amounts of structured data locally.

## 5. Backend, networking and APIs

- **Endpoint:** A specific address or operation an API exposes.
- **HTTP (Hypertext Transfer Protocol):** The set of rules browsers and servers use to exchange requests and responses.
- **HTTPS:** HTTP carried over an encrypted TLS connection.
- **REST (Representational State Transfer):** An architectural style commonly used to design resource-based web APIs.
- **GraphQL:** A query language and API approach that lets clients request specified fields of data.
- **RPC (Remote Procedure Call):** A way to request that a function be executed by another process or system.
- **Request:** A message asking a system to retrieve information or perform an action.
- **Response:** The message returned after a request is handled.
- **HTTP method:** The kind of action requested, such as GET, POST, PUT, PATCH, or DELETE.
- **GET:** An HTTP method intended to retrieve information.
- **POST:** An HTTP method commonly used to submit data or initiate an operation.
- **PUT:** An HTTP method intended to create or replace the state of a target resource.
- **PATCH (HTTP):** An HTTP method intended to apply a partial change to a resource.
- **DELETE:** An HTTP method intended to remove a resource's association with its target URI.
- **Status code:** A numeric HTTP result indicating whether a request succeeded, failed, or requires another action.
- **200 OK:** A status code indicating successful handling of a request.
- **201 Created:** A status code indicating a resource was successfully created.
- **400 Bad Request:** A status code indicating the request cannot be processed because of a client-side problem.
- **401 Unauthorized:** A status code commonly indicating missing or invalid authentication.
- **403 Forbidden:** A status code indicating the server refuses to allow the requested action.
- **404 Not Found:** A status code indicating a requested resource could not be found or is not being disclosed.
- **429 Too Many Requests:** A status code indicating the client has exceeded a request limit.
- **500 Internal Server Error:** A status code indicating an unexpected server problem.
- **JSON (JavaScript Object Notation):** A text format commonly used to exchange structured data between systems.
- **XML (Extensible Markup Language):** A text format that represents structured information using tags.
- **Payload:** The data carried inside a message or request.
- **Header:** Metadata sent with a network message, such as its content type or authentication information.
- **Middleware:** Code that runs between receiving a request and completing its handling.
- **Webhook:** An automatic notification sent from one system to another when an event occurs.
- **Polling:** Repeatedly checking a service for new data or changes.
- **WebSocket:** A persistent network connection that allows both ends to exchange messages in near real time.
- **SSE (Server-Sent Events):** A standard way for a server to send a stream of updates to a browser over HTTP.
- **Streaming:** Sending information in pieces as it becomes available, rather than waiting for the complete result.
- **CORS (Cross-Origin Resource Sharing):** Browser-related rules controlling whether a web page may read responses from another origin.
- **DNS (Domain Name System):** Converts human-readable domain names into network information used to locate services.
- **IP address:** A numerical address used to identify a device or interface on a network.
- **Port:** A numbered network entry point used to direct traffic to a service.
- **URL (Uniform Resource Locator):** An address identifying where a resource can be accessed.
- **Domain name:** A human-readable internet address, such as a company website name.
- **Subdomain:** A named section of a domain, such as staging.example.com.
- **Proxy:** A system that forwards requests on behalf of another system.
- **Reverse proxy:** A service in front of servers that receives requests and routes them to the appropriate backend.
- **Gateway:** An entry point that manages access to backend services or networks.
- **API gateway:** A gateway that routes API requests and may enforce authentication, quotas, or other policies.
- **API contract:** An agreed description of an API's inputs, outputs, behavior, and error conditions.
- **OpenAPI:** A standard format for describing HTTP APIs in a way people and tools can understand.
- **Rate limiting:** Restricting how frequently requests can be made to a service.
- **Pagination:** Returning records in manageable groups rather than all at once.
- **Timeout:** The maximum period a system waits before treating an operation as failed or incomplete.
- **Retry:** Attempting an operation again after a failure.
- **Exponential backoff:** Increasing the time between retries to avoid overwhelming a struggling service.
- **Idempotency:** Designing an operation so repeating the same request does not cause unintended additional changes.
- **Integration:** Connecting separate systems so they can exchange data or work together.

## 6. Databases and data management

- **Database:** An organized system for storing and retrieving information.
- **DBMS (Database Management System):** Software that manages databases and the operations performed on them.
- **Relational database:** A database that organizes information into tables and supports relationships between records.
- **NoSQL:** A broad category of databases that use models other than traditional relational tables, such as documents or key-value pairs.
- **Document database:** A database that stores structured documents rather than primarily using rows and columns.
- **Table:** A structured collection of records with defined fields.
- **Row / record:** One stored entry in a table, such as one customer.
- **Column / field:** A named piece of information stored in a record, such as a customer's email.
- **Schema:** The formal structure of stored data, including tables, fields, relationships, and rules.
- **Primary key:** A field or combination of fields that uniquely identifies a row.
- **Foreign key:** A field or combination of fields that links a row to an allowed record in a related table.
- **Unique constraint:** A rule preventing specified values or combinations from appearing more than once.
- **Not-null constraint:** A rule requiring a field to have a value rather than SQL NULL.
- **Check constraint:** A database rule requiring stored values to meet a defined condition.
- **Index:** A structure that helps a database find records faster, usually at some additional storage and write cost.
- **Query:** A request to read or manipulate data in a database.
- **Join:** Combining records from related tables in a query.
- **View:** A saved database query that can be accessed much like a table.
- **Materialized view:** Stored results of a query that can be refreshed when the underlying data changes.
- **Stored procedure:** A named routine saved in a database that performs a defined set of operations.
- **Database function:** A reusable database routine that can return a value or set of records.
- **Trigger:** Logic that runs automatically when a specified database event occurs.
- **CRUD (Create, Read, Update, Delete):** The four basic operations for managing stored records.
- **Transaction:** A group of database operations treated as a single unit of work.
- **ACID (Atomicity, Consistency, Isolation, Durability):** Four properties describing reliable database transactions.
- **Atomicity:** Ensuring a grouped operation succeeds completely or none of its changes are committed.
- **Consistency (database):** Keeping data compliant with defined integrity rules when transactions complete.
- **Isolation:** Controlling how simultaneous transactions can see and affect one another.
- **Durability:** Ensuring that committed data survives failures within the database's durability guarantees.
- **Referential integrity:** Ensuring relationships between records remain valid.
- **Data integrity:** Maintaining the accuracy, validity, and consistency of stored information.
- **Normalization:** Organizing relational data to reduce unnecessary duplication and update inconsistencies.
- **Denormalization:** Intentionally duplicating or combining information to simplify or accelerate access.
- **Migration:** A controlled change to a database's structure or data, usually tracked as code.
- **Seed data:** Initial or example information inserted into a database for setup or testing.
- **ORM (Object-Relational Mapping):** A way of interacting with relational databases using programming-language objects and methods.
- **Query plan:** A database's plan for locating and combining data to answer a request.
- **N+1 query problem:** Making many individual database requests for related records that could often be retrieved in fewer queries.
- **Connection pool:** A reusable collection of database connections that avoids repeatedly creating new ones.
- **Replication:** Copying database changes to other instances for availability, performance, or recovery.
- **Sharding:** Distributing portions of a database's records across separate machines or instances.
- **Partitioning:** Splitting a table or dataset into smaller organized portions.
- **Soft delete:** Marking a record as deleted without immediately removing it from storage.
- **Hard delete:** Removing a record from the active database rather than only marking it as deleted.
- **Cascade delete:** Automatically deleting dependent records when a related parent record is deleted.
- **Backup:** A recoverable copy of data or system information.
- **Restore:** Recovering a database or files from a backup.
- **PITR (Point-in-Time Recovery):** Restoring data to an available recovery point at a selected time.
- **Object storage:** A storage service that stores files and associated information as objects identified by keys.
- **Data retention:** Rules determining how long information is kept before deletion or archival.
- **Data lifecycle:** The path information takes from creation and use through storage, archival, and removal.
- **Data model:** A representation of how data is structured and how records relate to one another.
- **ERD (Entity Relationship Diagram):** A diagram showing database entities, their fields, and relationships.
- **ETL (Extract, Transform, Load):** Retrieving data, preparing it, and inserting it into a target system.
- **Source of truth:** The authoritative place where a particular fact or record is maintained.
- **Audit log:** A record of important actions, changes, and associated identities or times.
- **Append-only log:** A record that accepts new entries without normally modifying or removing earlier ones.
- **Reconciliation:** Comparing records from different sources and resolving discrepancies.
- **Data provenance:** Information about where data came from and how it was produced or modified.

## 7. Architecture and engineering principles

- **Software architecture:** The overall organization of a system, its major parts, and how those parts communicate.
- **Monolith:** An application whose major features are packaged and deployed together.
- **Modular monolith:** A single deployable application organized into distinct, well-defined internal modules.
- **Microservices:** An architecture that splits functionality into separately deployed services with defined interfaces.
- **Service-oriented architecture (SOA):** Organizing software around services with specific responsibilities.
- **Serverless:** Running code through a managed platform without directly operating the underlying servers.
- **Event-driven architecture:** Designing components to respond to published events instead of relying only on direct requests.
- **Local-first architecture:** Designing an application around data and operations available on the user's own device, with remote synchronization when applicable.
- **Offline-first:** Designing key workflows to remain usable when an internet connection is unavailable.
- **Cloud-native:** Designing software to take advantage of managed or distributed cloud infrastructure and operational patterns.
- **Single tenant:** A system or deployed instance dedicated to one customer or organization.
- **Multi-tenant:** A system serving multiple customers or organizations with appropriately separated data and access.
- **Domain model:** A code representation of the real-world concepts and rules relevant to an application.
- **Business logic:** The rules that determine how a product operates, such as billing calculations or approval requirements.
- **Domain-driven design (DDD):** Designing software around the business concepts, rules, and terminology of its problem area.
- **Layered architecture:** Separating responsibilities into layers, such as presentation, business logic, and storage.
- **Clean architecture:** An approach that keeps core business rules independent of external frameworks, interfaces, and infrastructure.
- **Hexagonal architecture (ports and adapters):** Separating core logic from external systems using defined interfaces and replaceable connectors.
- **Adapter:** Code that translates between a system's own interface and another system's interface.
- **Service layer:** Code that coordinates business operations between callers and data or domain logic.
- **Repository pattern:** An interface that represents access to stored domain records while hiding storage details.
- **Dependency injection:** Supplying the dependencies a piece of code needs rather than making it create them internally.
- **Separation of concerns:** Keeping different responsibilities in distinct parts of the code.
- **Encapsulation:** Hiding internal implementation details and exposing a controlled way to use a component.
- **Composition:** Building functionality by combining smaller pieces.
- **Inheritance:** Creating a class that receives or extends behavior from another class.
- **Polymorphism:** Allowing different implementations to be used through a common interface.
- **Coupling:** How strongly one part of a system depends on another.
- **Cohesion:** How closely the responsibilities within a module belong together.
- **SOLID:** Five design principles intended to make object-oriented code easier to change and maintain.
- **SRP (Single Responsibility Principle):** Giving a component one coherent responsibility or reason to change.
- **OCP (Open/Closed Principle):** Designing parts that can be extended without repeatedly modifying stable existing logic.
- **LSP (Liskov Substitution Principle):** Ensuring interchangeable implementations honor the behavior expected by their shared contract.
- **ISP (Interface Segregation Principle):** Keeping interfaces narrow so callers do not depend on features they do not use.
- **DIP (Dependency Inversion Principle):** Having high-level rules and low-level implementations depend on suitable abstractions.
- **DRY (Don't Repeat Yourself):** Avoiding duplicated knowledge or rules that must otherwise be kept in sync.
- **KISS (Keep It Simple):** Favoring straightforward solutions over unnecessary complexity.
- **YAGNI (You Aren't Gonna Need It):** Avoiding speculative functionality until there is a demonstrated need.
- **Overengineering:** Adding more complexity or infrastructure than the actual requirements justify.
- **Underengineering:** Omitting necessary design, security, reliability, or validation work to meet the requirements.
- **Technical debt:** Future work or risk created by choices that make a system harder to change, operate, or maintain.
- **Code smell:** A pattern that suggests possible design problems, although it is not automatically a defect.
- **Refactoring:** Improving the internal structure of code while preserving its intended observable behavior.
- **Rewrite:** Replacing a substantial part of an existing implementation with a new one.
- **Legacy code:** Existing code inherited from earlier development, often still relied on by users.
- **Backward compatibility:** Allowing existing clients or data formats to continue working after a change.
- **Breaking change:** A change that requires existing users, integrations, or dependent code to adapt.
- **Contract:** A documented agreement about expected behavior, inputs, outputs, or boundaries between components.
- **Invariant:** A condition that must remain true for the system to be considered valid.
- **Single source of truth:** Maintaining one authoritative representation of a fact rather than independent competing copies.
- **State machine:** A model that defines valid states and allowed transitions between them.
- **Finite state machine (FSM):** A state machine with a finite set of defined states.
- **Orchestration:** Coordinating multiple steps or services from a controlling workflow.
- **Choreography:** Coordinating components through events or signals without a central controller for every step.
- **Message queue:** A system that stores messages until a worker or service can process them.
- **Worker:** A process that performs assigned work, often in the background.
- **Job scheduler:** A system that decides when certain tasks should run.
- **Cron job:** A task scheduled to run at specified times using a recurring schedule.
- **Event sourcing:** Storing changes as a sequence of events from which current state can be reconstructed.
- **CQRS (Command Query Responsibility Segregation):** Separating operations that change information from operations that read information.
- **Dead-letter queue:** A place for messages that could not be processed successfully after the configured handling attempts.
- **Design pattern:** A reusable approach to a recurring software design problem.
- **Singleton:** A pattern that restricts a particular component to one shared instance in a defined context.
- **Factory:** Code responsible for creating objects without requiring callers to handle all creation details.
- **Observer pattern:** Allowing subscribers to receive notifications when another object or system changes.
- **Circuit breaker:** A mechanism that temporarily stops requests to a failing service to prevent repeated failures.
- **ADR (Architecture Decision Record):** A concise record of an important architecture decision, its reasons, and tradeoffs.
- **Tradeoff:** Choosing one benefit at the cost of another, such as simplicity versus flexibility.

## 8. Git, collaboration and code management

- **Repository (repo):** A project's files and version control history.
- **Remote:** A named connection to a version control repository stored elsewhere.
- **Clone:** Creating a local copy of a repository and its history.
- **Fork:** Creating a separate repository based on another repository, often to develop changes independently.
- **Branch:** An independent line of development based on a point in the project's history.
- **Main branch:** The primary branch representing the project's accepted or production-ready code under its workflow.
- **Staging branch:** A branch used by some teams to combine and validate changes before production release.
- **Feature branch:** A branch dedicated to a particular improvement or task.
- **Commit:** A recorded set of changes in version control.
- **Commit hash (SHA):** An identifier associated with a particular Git object, including a commit.
- **Diff:** A comparison showing what changed between two versions of files.
- **Patch (Git):** A representation of changes that can often be applied to code.
- **Push:** Sending local commits or reference updates to a remote repository.
- **Fetch:** Downloading updates from a remote repository without automatically integrating them into the current branch.
- **Pull:** Downloading remote changes and integrating them into the current branch according to configuration.
- **Merge:** Combining changes from different development lines.
- **Merge conflict:** A situation where Git cannot automatically reconcile competing changes.
- **Rebase:** Replaying commits onto a different base, producing new commit identities.
- **Cherry-pick:** Applying the changes from a selected commit to another branch.
- **Squash merge:** Combining a branch's changes into one new commit on the target branch.
- **Revert:** Creating a new change that reverses the effect of an earlier commit.
- **Git reset:** Moving a Git reference and potentially updating staged or working files, depending on its mode.
- **Stash:** Temporarily setting aside uncommitted changes.
- **Working tree:** The project's files currently present in the local checkout.
- **Staging area (Git index):** The set of selected changes prepared for the next commit.
- **Tag:** A named reference often used to identify a released version.
- **Release:** A named version of software made available under a defined distribution process.
- **PR (Pull Request):** A proposal to merge changes into another branch, providing a place for review and checks.
- **Code review:** Examining a proposed code change for correctness, clarity, security, and maintainability.
- **Branch protection:** Repository rules requiring specified conditions before protected branches can be changed.
- **Required check:** An automated result that must meet policy before a change may be merged.
- **CODEOWNERS:** A repository file used to designate ownership or review responsibility for selected paths.
- **Issue:** A tracked unit of work, such as a bug, request, or improvement.
- **Milestone:** A grouping or target used to track progress toward a significant delivery.
- **Monorepo:** A single repository containing multiple related applications or packages.
- **Polyrepo:** A structure that keeps related applications or services in separate repositories.
- **Workspace (package manager):** A group of related packages managed within one repository.
- **Lockfile:** A file recording resolved dependency versions to help reproduce installations.
- **Semantic versioning (SemVer):** A versioning convention using major, minor, and patch numbers to communicate compatibility intentions.
- **Changelog:** A record of notable changes across versions.
- **Blame (Git):** A tool showing which commit last changed each tracked line of a file.

## 9. Testing, quality assurance and debugging

- **QA (Quality Assurance):** Activities intended to ensure software meets agreed quality requirements.
- **Test case:** A particular scenario with conditions, actions, and expected outcomes.
- **Test suite:** A collection of related automated or manual tests.
- **Unit test:** A test of a small unit of behavior, usually isolated from external systems.
- **Integration test:** A test checking that multiple components or services work together.
- **E2E (End-to-End) test:** A test of a complete user or system journey across its relevant components.
- **Smoke test:** A limited check that critical functionality works well enough for further use or testing.
- **Regression test:** A test that protects previously working behavior from being broken by later changes.
- **Acceptance test:** A test verifying that a requirement or agreed user outcome is met.
- **UAT (User Acceptance Testing):** Testing performed by intended users or their representatives to determine whether software meets their needs.
- **Contract test:** Testing whether communicating systems honor their agreed interface and behavior.
- **Visual regression test:** Comparing rendered screens to approved visual expectations to detect unintended changes.
- **Accessibility test:** Checking whether an application is usable by people with different abilities and assistive technologies.
- **Performance test:** Measuring system speed, resource use, or capacity under specified conditions.
- **Load test:** Measuring how the system behaves under a representative or expected workload.
- **Stress test:** Increasing workload beyond normal levels to discover limits or failure behavior.
- **Soak test:** Running a system for an extended period to uncover problems that develop over time.
- **Security test:** Evaluating whether software protects data and access against relevant threats.
- **Negative test:** Checking that invalid or prohibited actions are handled safely and correctly.
- **Boundary test:** Checking values near the limits of an allowed range or condition.
- **Edge case:** An unusual but possible situation near the limits of expected behavior.
- **Happy path:** The normal sequence in which a user's action succeeds as intended.
- **Failure path:** The sequence in which something goes wrong and the application must handle it.
- **Assertion:** A test statement checking that an observed result matches an expected result.
- **Fixture:** Prepared data, files, or setup used to make a test repeatable.
- **Mock:** A test replacement that imitates a dependency and may verify how it is called.
- **Stub:** A simplified test replacement that supplies predetermined behavior or results.
- **Fake:** A lightweight working implementation used in place of a real dependency during testing.
- **Test double:** A general name for a replacement dependency used in a test.
- **Test coverage:** A measure of how much code or behavior is exercised by tests; coverage alone does not prove correctness.
- **Flaky test:** A test that sometimes passes and sometimes fails without a meaningful change to the behavior being tested.
- **Deterministic test:** A test designed to give consistent results under the same conditions.
- **TDD (Test-Driven Development):** Writing a failing test, implementing behavior to pass it, and then improving the code.
- **BDD (Behavior-Driven Development):** Describing and verifying software behavior using examples of expected outcomes.
- **Fail-to-pass test:** A test that fails because of the original defect and passes after the intended fix.
- **Pass-to-pass test:** A test of existing correct behavior that should pass both before and after a change.
- **Test oracle:** The rule, reference result, or evidence used to determine whether a test outcome is correct.
- **Verifier:** A mechanism for checking whether a proposed solution meets the required outcomes.
- **Reproduction steps:** A repeatable sequence that demonstrates a reported problem.
- **Bug:** A defect causing software to behave incorrectly.
- **Regression:** A defect introduced into functionality that previously worked.
- **Debugging:** Investigating the cause of incorrect software behavior.
- **Debugger:** A tool for inspecting running code, values, and execution.
- **Breakpoint (debugging):** A specified place where program execution pauses for inspection.
- **Root cause:** The underlying condition responsible for a problem rather than only its visible symptom.
- **Static analysis:** Examining code without executing it to find potential problems or policy violations.
- **Dynamic analysis:** Examining software while it runs to discover issues in its behavior.
- **Linting:** Automatically checking source code for mistakes or coding-rule violations.
- **Type checking:** Verifying that values and operations match the types expected by the code.
- **Quality gate:** A defined set of checks that must pass before a change can progress.
- **Preflight check:** A set of checks performed before a build, deployment, or other important operation.
- **Test evidence:** Recorded results, screenshots, logs, or reports demonstrating what was actually tested.
- **Defect severity:** How serious the impact of a problem is.
- **Defect priority:** How urgently the team should address a problem.
- **Technical debt audit:** A review of evidence identifying accumulated maintenance risks, avoidable complexity, and related costs.

## 10. Security, identity and privacy

- **Authentication (AuthN):** Verifying who a user or system is.
- **Authorization (AuthZ):** Determining what an authenticated or anonymous user is allowed to do.
- **RBAC (Role-Based Access Control):** Assigning permissions according to roles such as administrator or team member.
- **ABAC (Attribute-Based Access Control):** Determining access using characteristics of the user, resource, action, or environment.
- **Permission:** The right to perform a particular action or access particular information.
- **Least privilege:** Granting only the access required to perform an authorized task.
- **Tenant isolation:** Preventing one customer or organization from accessing another customer's data or resources without authorization.
- **SSO (Single Sign-On):** Signing in through a shared identity provider to access connected services.
- **MFA (Multi-Factor Authentication):** Verifying identity using more than one independent category of evidence.
- **Passkey:** A cryptographic sign-in credential designed to avoid relying on a traditional password.
- **OAuth 2.0:** A framework for granting one application limited access to protected resources.
- **OIDC (OpenID Connect):** An identity layer built on OAuth 2.0 that supports verifying a user's identity.
- **Session:** An ongoing authenticated or otherwise identified period of interaction with a system.
- **Cookie:** Data stored by a browser and sent with applicable web requests.
- **Access token:** A credential a client presents to access a protected resource with granted permissions.
- **Refresh token:** A credential used to obtain a new access token under an authorization system.
- **JWT (JSON Web Token):** A compact format for conveying claims, commonly signed to make unauthorized changes detectable.
- **API key:** A credential used to identify or authorize an application or integration, depending on the service.
- **Service account:** An identity assigned to software or automation rather than a human user.
- **Secret:** Confidential data used to authenticate or protect a system, such as a private key or credential.
- **Secret manager:** A service for storing, controlling, and retrieving sensitive credentials.
- **Secret rotation:** Replacing a credential and retiring its previous value.
- **Encryption:** Transforming information so that it cannot be understood without an authorized decryption method or key.
- **Encryption at rest:** Protecting stored information using encryption.
- **Encryption in transit:** Protecting information with encryption while it travels between systems.
- **TLS (Transport Layer Security):** A protocol used to protect communication over a network.
- **Hashing:** Transforming data into a fixed-size representation using an algorithm designed for specific properties.
- **Password hashing:** Using a specialized, deliberately costly hashing scheme with appropriate salts to store password verifiers.
- **Salt:** A typically unique, nonsecret value added to password hashing to protect against reused precomputed results.
- **Digital signature:** Cryptographic evidence used to verify the origin and integrity of signed information.
- **Code signing:** Applying a digital signature to software so its publisher and integrity can be checked.
- **Input validation:** Checking that submitted information meets the required format and constraints.
- **Sanitization:** Removing or transforming unsafe content for a particular use.
- **Output encoding:** Representing data safely for its output context so it is not accidentally interpreted as executable instructions or markup.
- **SQL injection:** A weakness where untrusted input can alter the meaning of database commands.
- **XSS (Cross-Site Scripting):** A weakness that lets untrusted content execute as browser-side code in a site's context.
- **CSRF (Cross-Site Request Forgery):** Causing a browser to make an unintended authenticated request.
- **SSRF (Server-Side Request Forgery):** A weakness where someone can induce a server to make unauthorized network requests.
- **IDOR (Insecure Direct Object Reference):** Accessing a resource through an identifier when proper authorization checks are missing.
- **CSP (Content Security Policy):** Browser rules that restrict which resources and scripts a web page may load or execute.
- **Vulnerability:** A weakness that may be exploited to compromise a system.
- **Exploit:** A method or code that takes advantage of a vulnerability.
- **Attack surface:** The exposed interfaces, features, and paths through which a system may be attacked.
- **Threat model:** A structured analysis of what could go wrong, what assets need protection, and which safeguards are needed.
- **Security boundary:** A defined point where trust or access changes and controls must be enforced.
- **Defense in depth:** Using multiple complementary safeguards so that one failure does not remove all protection.
- **Zero trust:** A security approach that continually evaluates access rather than granting trust merely because something is inside a network.
- **SAST (Static Application Security Testing):** Reviewing source or compiled code for security weaknesses without running the application.
- **DAST (Dynamic Application Security Testing):** Evaluating a running application for security weaknesses.
- **SCA (Software Composition Analysis):** Examining software dependencies for security, licensing, and inventory concerns.
- **CVE (Common Vulnerabilities and Exposures):** A standardized identifier for a publicly cataloged vulnerability.
- **CVSS (Common Vulnerability Scoring System):** A standardized method for describing vulnerability severity.
- **SBOM (Software Bill of Materials):** An inventory of software components and their versions.
- **Supply chain security:** Protecting software against threats introduced through dependencies, tools, builds, or distribution.
- **PII (Personally Identifiable Information):** Information that identifies or can be linked to a particular person.
- **Data minimization:** Collecting and keeping only the information reasonably needed for a stated purpose.
- **Data redaction:** Removing or obscuring sensitive information from displayed or stored content.
- **Anonymization:** Transforming data so individuals cannot reasonably be identified from the result.
- **Pseudonymization:** Replacing identifying information with substitute values while preserving a controlled ability to link records.
- **Consent:** An individual's agreement to specified collection, use, or processing of information.
- **Privacy by design:** Considering privacy protections from the beginning rather than adding them after development.
- **Security incident:** An event that threatens or compromises confidentiality, integrity, or availability.
- **Penetration test:** An authorized assessment of a system for exploitable security weaknesses.
- **Security patch:** A software change intended to address a security weakness.

## 11. Deployment, cloud infrastructure and operations

- **Environment:** A distinct setup in which an application runs, with its own configuration and resources.
- **Local development:** Running or modifying software on a developer's own machine.
- **Development environment:** A setup used to implement and experiment with changes.
- **Staging environment:** A production-like setup used to validate changes before public release.
- **Production environment:** The actual system relied upon by real users.
- **Environment variable:** A value provided to running software to configure a particular environment.
- **.env file:** A file convention commonly used to supply environment variables; sensitive versions should be protected.
- **Deployment:** Making a prepared software version run in a target environment.
- **CI (Continuous Integration):** Frequently integrating code and automatically checking whether changes work together.
- **CD (Continuous Delivery):** Keeping software in a releasable state so it can be deployed through a controlled process.
- **Continuous deployment:** Automatically deploying qualifying changes once the required checks pass.
- **CI/CD pipeline:** An automated sequence of checks, builds, and delivery steps.
- **DevOps:** Practices that bring software development and operational responsibilities together.
- **IaC (Infrastructure as Code):** Defining infrastructure and its configuration in version-controlled code.
- **Container:** An isolated environment used to run software along with its required dependencies.
- **Container image:** A template containing the files and configuration used to create a container.
- **Dockerfile:** A text file describing steps to build a Docker-compatible container image.
- **Docker Compose:** A tool for defining and running related containers as a group.
- **Kubernetes (K8s):** A platform for coordinating the deployment and operation of containerized applications.
- **Virtual machine (VM):** A software-defined computer running an operating system within a host environment.
- **Bare metal:** Running software directly on a physical server rather than in a virtual machine.
- **Cloud computing:** Using remotely hosted computing resources and services on demand.
- **IaaS (Infrastructure as a Service):** Renting raw infrastructure such as virtual servers and networking.
- **PaaS (Platform as a Service):** Using a managed application platform that handles much of the underlying infrastructure.
- **BaaS (Backend as a Service):** Using managed backend capabilities such as databases, authentication, and storage.
- **SaaS (Software as a Service):** Software delivered as an ongoing hosted service, often through a subscription.
- **Managed service:** A service whose underlying operations are largely handled by a provider.
- **Region:** A geographic area where cloud infrastructure is located.
- **Availability zone:** A separated infrastructure location within a cloud region designed to limit shared failures.
- **CDN (Content Delivery Network):** Distributed infrastructure that serves content from locations closer to users.
- **Load balancer:** A service that distributes incoming work among multiple targets.
- **Autoscaling:** Automatically adjusting available computing resources based on workload or policy.
- **Provisioning:** Creating or configuring the resources required for a system to run.
- **Emulator:** Software that imitates another environment or system for development and testing.
- **Preview deployment:** A temporary or separate deployment used to evaluate proposed changes.
- **Release candidate (RC):** A version intended for final qualification before becoming an official release.
- **Alpha release:** An early version distributed for limited evaluation, often before all functionality is complete.
- **Beta release:** A pre-release version given to selected or broader users to evaluate actual behavior.
- **Feature flag:** A control that allows selected functionality to be switched on or off without necessarily redeploying code.
- **Kill switch:** A control designed to disable a problematic feature or integration quickly.
- **Blue-green deployment:** Maintaining separate old and new deployment environments and switching traffic between them.
- **Canary release:** Introducing a new version to a limited portion of traffic or users before expanding the rollout.
- **Rolling deployment:** Updating running application instances gradually instead of replacing all of them at once.
- **Rollback:** Restoring a previous working version or configuration after a problematic change.
- **Hotfix:** A focused correction made to address an urgent problem.
- **Release gate:** A required condition or approval before software can be released.
- **Deployment drift:** Differences between the intended environment configuration and what is actually running.
- **Runbook:** Step-by-step operational instructions for handling recurring tasks or incidents.
- **Disaster recovery (DR):** Planning and processes for restoring essential services following a major failure.
- **RTO (Recovery Time Objective):** The target time within which a service should be restored after a disruption.
- **RPO (Recovery Point Objective):** The target maximum acceptable gap in recoverable data measured in time.

## 12. Performance, reliability and observability

- **Observability:** The ability to understand what a system is doing from evidence it produces.
- **Monitoring:** Automatically tracking system health and behavior against expected conditions.
- **Telemetry:** Measurements and event data produced by running software.
- **Log:** A recorded message describing something that occurred in a system.
- **Structured logging:** Writing log messages as consistently named fields that can be searched and analyzed.
- **Metric:** A numeric measurement tracked over time.
- **Trace:** A record showing how a request or operation traveled through a system.
- **Distributed tracing:** Connecting traces across multiple services to understand a complete request.
- **Correlation ID:** A shared identifier used to connect records relating to the same operation.
- **Alert:** A notification that a monitored condition requires attention.
- **Dashboard (monitoring):** A view of metrics and current operating conditions.
- **Latency:** The time required for an operation or response.
- **Throughput:** The amount of work a system can complete in a given period.
- **Concurrency:** Multiple tasks making progress within overlapping periods.
- **Parallelism:** Multiple tasks executing at the same time.
- **Race condition:** Incorrect or unexpected behavior caused by the timing or order of concurrent operations.
- **Deadlock:** A situation where operations wait on one another and cannot proceed.
- **Memory leak:** Memory that remains allocated unnecessarily over time.
- **Bottleneck:** The part of a system that limits overall speed or capacity.
- **Profiling:** Measuring which parts of a program consume time, memory, or other resources.
- **Benchmark:** A repeatable measurement used to compare performance.
- **Cache:** A stored copy of information used to avoid repeated expensive work.
- **Cache invalidation:** Deciding when cached information must be removed or refreshed because it may no longer be correct.
- **TTL (Time to Live):** A duration after which a cached item, token, or other record is considered expired.
- **CDN caching:** Keeping copies of eligible content at distributed network locations so requests can be served faster.
- **Optimization:** Improving the use of time, memory, bandwidth, or other resources while maintaining required behavior.
- **Scalability:** A system's ability to handle growing work by using additional resources or efficiency improvements.
- **Vertical scaling:** Increasing the resources of a single machine or instance.
- **Horizontal scaling:** Adding more machines or service instances.
- **Availability:** The extent to which a service is accessible and functioning when required.
- **Reliability:** The ability of software to perform its intended behavior consistently over time.
- **Resilience:** The ability to withstand disruption and recover or continue operating.
- **Fault tolerance:** Continuing required operations despite certain component failures.
- **Redundancy:** Maintaining additional components or copies so one failure does not necessarily stop the system.
- **Failover:** Switching work to a backup resource when the primary resource fails.
- **Graceful degradation:** Preserving critical functionality when less important capabilities are unavailable.
- **Single point of failure (SPOF):** A component whose failure can cause an entire service or critical function to stop.
- **Health check:** An automated test that reports whether a service is operating adequately.
- **Uptime:** The proportion of time a system is available.
- **Downtime:** A period when a system is unavailable or unusable.
- **SLI (Service Level Indicator):** A measured value describing service behavior, such as successful request percentage.
- **SLO (Service Level Objective):** A defined target for an indicator over a stated period.
- **SLA (Service Level Agreement):** A formal commitment describing service expectations and potentially remedies.
- **Error budget:** The amount of unreliability allowed within a defined service-level target.
- **Incident response:** Coordinated actions to detect, investigate, mitigate, and recover from an operational problem.
- **Postmortem:** A review after an incident that documents findings and actions to reduce recurrence.
- **CAP theorem:** A principle explaining that, during a network partition, a distributed data system cannot always guarantee both specified strong consistency and availability.
- **Eventual consistency:** A model in which replicated information may temporarily differ but converges after updates stop and successful synchronization occurs.

## 13. Product design, accessibility and usability

- **UI (User Interface):** The visible and interactive elements people use to operate software.
- **UX (User Experience):** The overall experience of using a product, including understanding, effort, satisfaction, and outcomes.
- **UX research:** Studying users and their real needs to inform product design.
- **User journey:** The series of steps a person takes to reach a goal through the product.
- **User flow:** The sequence of screens or actions used to complete a specific task.
- **Information architecture:** Organizing information and navigation so users can find what they need.
- **Wireframe:** A basic sketch showing how content and controls will be arranged.
- **Mockup:** A more detailed visual representation of a proposed interface.
- **Prototype:** A preliminary representation used to explore or test an idea before full implementation.
- **Usability:** How effectively, efficiently, and comfortably people can use a product.
- **Usability testing:** Observing people performing tasks to identify problems with the product.
- **Accessibility (a11y):** Making software usable by people with a wide range of abilities.
- **WCAG (Web Content Accessibility Guidelines):** Guidelines for making web content more accessible.
- **ARIA (Accessible Rich Internet Applications):** Attributes and roles that provide accessibility information when native interface semantics are insufficient.
- **Keyboard navigation:** Operating an interface using keyboard commands instead of a mouse.
- **Focus management:** Controlling which interface element receives keyboard input at a given time.
- **Screen reader:** Assistive software that presents interface information through speech or braille.
- **Alt text:** A text alternative that conveys relevant information about an image.
- **Color contrast:** The difference in brightness between visual elements that affects readability.
- **Affordance:** A property or cue that helps someone understand what actions are possible.
- **Progressive disclosure:** Revealing additional details or controls when they become relevant rather than showing everything at once.
- **Onboarding:** Guiding new users through what they need to get started.
- **UX friction:** Unnecessary effort, uncertainty, or delay that makes a user task harder.
- **Microcopy:** Short interface text that helps people understand or complete actions.
- **Localization (l10n):** Adapting software to a particular language or regional audience.
- **Internationalization (i18n):** Preparing software to support multiple languages and regional conventions.
- **SEO (Search Engine Optimization):** Improving a website so search engines can discover, understand, and present its relevant content.
- **Metadata:** Information describing other information, such as a page title or file creation date.
- **Sitemap:** A structured listing of website URLs that helps search engines discover pages.
- **Canonical URL:** The preferred URL for content that may be reachable through multiple addresses.
- **Robots.txt:** A file communicating crawler-access rules to cooperating search engines and other crawlers; it does not secure private content.
- **Core Web Vitals:** User-experience metrics used to assess important aspects of web loading, responsiveness, and visual stability.
- **Analytics:** Measuring and interpreting behavior or outcomes to better understand how a product is used.
- **Conversion:** A desired user action, such as registering or completing a purchase.
- **Funnel:** A series of measured steps through which users progress toward a desired action.
- **A/B test:** Comparing alternative experiences across controlled groups to evaluate a measurable outcome.

## 14. Mobile and desktop application development

- **Native application:** An application built for a particular operating system using its supported platform capabilities.
- **Cross-platform application:** Software developed to run on multiple operating systems, often with shared code.
- **Hybrid application:** An application that combines web-based interface code with a native application container or capabilities.
- **OS (Operating System):** System software managing hardware, applications, and device functions.
- **App sandbox:** An isolated operating-system environment limiting an application's access to other data and resources.
- **Device permission:** Authorization for an application to use capabilities such as the camera, microphone, or location.
- **Push notification:** A message delivered to a device through an operating-system notification service.
- **Deep link:** A link that opens a specific destination or action in an application.
- **Universal link / App link:** A verified web URL that a supported mobile platform can route into an installed app.
- **App lifecycle:** The states an application passes through as it launches, becomes active, moves to the background, and closes.
- **Background task:** Work performed while an application is not the active foreground interface, subject to platform rules.
- **APK (Android Package):** An installable application package for Android devices.
- **AAB (Android App Bundle):** A publishing format used to generate optimized Android installation packages.
- **IPA:** An iOS application archive containing a packaged app.
- **Installer:** A package or program that sets up desktop software on a computer.
- **Executable signing:** Signing desktop software files so operating systems or users can assess their publisher and integrity.
- **Notarization:** Apple's process for reviewing submitted macOS software for malicious content and certain signing requirements.
- **App store review:** A distribution platform's process for evaluating an app against its submission requirements.
- **TestFlight:** Apple's platform for distributing eligible pre-release iOS and other Apple-platform app builds to testers.
- **ADB (Android Debug Bridge):** A command-line tool for communicating with and testing Android devices.
- **Simulator:** Software that reproduces relevant aspects of an environment for testing without necessarily reproducing all hardware behavior.
- **Main process (Electron):** The process that manages application lifecycle, windows, and privileged desktop functionality.
- **Renderer process (Electron):** A process that renders a window's web-based interface.
- **Preload script (Electron):** Code loaded before page scripts that can expose carefully controlled desktop capabilities to the interface.
- **Context isolation:** Separating different JavaScript execution contexts to reduce direct access to privileged code.

## 15. AI, machine learning and agentic development

- **AI (Artificial Intelligence):** Computer systems designed to perform tasks associated with capabilities such as reasoning, recognition, prediction, or language use.
- **Machine learning (ML):** Building systems that learn patterns from data rather than relying only on explicitly programmed rules.
- **Deep learning:** A form of machine learning using neural networks with multiple computational layers.
- **Neural network:** A computational model composed of connected parameterized units that learn relationships from data.
- **Generative AI:** AI systems that produce new content, such as text, images, audio, video, or code.
- **LLM (Large Language Model):** A model trained on extensive data to process and generate language and related outputs.
- **Foundation model:** A broadly trained model that can be adapted or used for many downstream tasks.
- **Model:** A trained computational system used to produce predictions, classifications, or generated outputs.
- **Training:** Adjusting a model's parameters using data and an optimization process.
- **Inference:** Running a trained model to produce a result from given inputs.
- **Fine-tuning:** Further training an existing model for a particular task or behavior.
- **LoRA (Low-Rank Adaptation):** A technique that trains smaller parameter updates rather than retraining all parameters of a model.
- **Quantization:** Reducing the numerical precision of model weights or computations, often lowering memory requirements.
- **Token (AI):** A unit of text or other input representation processed by a model, not necessarily a full word.
- **Tokenizer:** A component that converts input into the token representation a model expects.
- **Context window:** The amount of input and generated content a model can handle in a given context, subject to its limits.
- **Prompt:** Information and instructions supplied to an AI model for a particular task.
- **System prompt:** High-priority instructions intended to guide model behavior within an application.
- **Prompt engineering:** Designing and refining instructions and input examples to improve AI output.
- **Prompt injection:** Untrusted content attempting to cause an AI system to follow instructions contrary to its intended task or rules.
- **Context engineering:** Selecting and organizing relevant instructions, data, and tool information for a model's task.
- **Grounding:** Connecting AI answers to relevant reference information or verified evidence.
- **Hallucination:** An AI output presenting invented or unsupported information as though it were true.
- **Embeddings:** Numerical representations of data that can help compare meaning or other learned relationships.
- **Vector database:** A data store designed for storing and searching vector representations.
- **Semantic search:** Searching based on meaning or related concepts rather than only exact keywords.
- **RAG (Retrieval-Augmented Generation):** Retrieving relevant information and providing it to a generative model before it produces a response.
- **Chunking:** Dividing information into smaller pieces for storage, retrieval, or processing.
- **Reranking:** Reordering retrieved results using an additional relevance evaluation.
- **Temperature (AI):** A sampling setting that influences the diversity or randomness of generated output when supported.
- **Structured output:** A model response constrained or validated against an expected data format.
- **Tool calling / function calling:** Allowing a model to request a structured action from an external tool or application.
- **AI agent:** A system that can use a model, tools, and a control loop to pursue a task.
- **Coding agent:** An AI agent configured to perform software development tasks.
- **Agentic workflow:** A process in which an AI system can evaluate progress, choose actions, and use tools within defined limits.
- **Agent orchestration:** Coordinating agents, tasks, and tool actions to complete a larger workflow.
- **Subagent:** An agent assigned a narrower portion of a larger task.
- **Multi-agent system:** A system involving multiple agents with coordinated or independent responsibilities.
- **Human-in-the-loop (HITL):** Requiring or enabling human involvement at specified points in an automated process.
- **Guardrail:** A constraint or verification designed to keep AI actions and outputs within acceptable boundaries.
- **Tool allowlist:** A defined collection of tools an agent is permitted to use.
- **Agent harness:** The surrounding software that manages model calls, tool access, state, execution, and evaluation.
- **Agent memory:** Information stored outside a model's current input and retrieved when useful for later tasks.
- **State controller:** Logic that determines the current workflow state and which actions or transitions are allowed.
- **Knowledge graph:** A representation of entities and the relationships connecting them.
- **Evaluation (eval):** A defined assessment of AI output, behavior, or task completion using measurable criteria.
- **Benchmark dataset:** A collection of test examples used to compare models or systems under specified conditions.
- **Reward hacking:** Satisfying an evaluation measure in a way that misses the actual intended goal.
- **Verifier leakage:** Exposing hidden evaluation information in a way that can let a model optimize for the test rather than solve the intended problem.
- **Human review:** A person's examination and judgment of generated code, actions, evidence, or results.
- **Model routing:** Selecting among available models based on the needs of a request.
- **Multimodal model:** A model that can process or generate more than one type of information, such as text and images.
- **On-device AI:** Running an AI model locally on a user's device rather than sending every inference request to a hosted service.
- **AI-assisted development:** Software engineering in which AI assists humans with implementation, review, research, testing, and related work.
- **Vibe coding:** An informal term generally describing development guided heavily by natural-language instructions and rapid AI-generated iteration, sometimes with limited inspection of the resulting code.
- **Agentic attribution:** Recording which work, actions, or outcomes are associated with a human, agent, or combination of participants.

## 16. Project delivery, requirements and commercial software

- **SDLC (Software Development Life Cycle):** The activities involved in planning, building, testing, delivering, operating, and improving software.
- **PRD (Product Requirements Document):** A document describing what a product should accomplish, for whom, and under which requirements.
- **Functional requirement:** A defined action or capability the software must provide.
- **Nonfunctional requirement (NFR):** A defined quality or constraint such as performance, accessibility, privacy, or reliability.
- **Stakeholder:** A person or group with an interest in the project's decisions or outcomes.
- **User story:** A short description of a desired capability from a user's perspective.
- **Use case:** A description of how a participant interacts with the system to accomplish a goal.
- **Acceptance criteria:** Specific conditions that must be satisfied for work to be considered complete.
- **Definition of done (DoD):** Shared conditions that work must meet before the team regards it as complete.
- **MVP (Minimum Viable Product):** The smallest coherent product capable of delivering its defined value and testing relevant assumptions.
- **POC (Proof of Concept):** A limited implementation used to determine whether an idea or technology is feasible.
- **Pilot:** A controlled introduction of a product to selected users or environments before wider adoption.
- **Backlog:** A prioritized collection of work that may need to be completed.
- **Epic:** A larger unit of work that can be divided into smaller deliverables or stories.
- **Sprint:** A defined working period used in Scrum to pursue a planned objective.
- **Agile:** An approach emphasizing iterative delivery, feedback, and adaptation.
- **Scrum:** An Agile framework with specified responsibilities, events, and artifacts.
- **Kanban:** A method of visualizing work and managing its flow toward completion.
- **Roadmap:** A directional plan showing intended outcomes or major initiatives over time.
- **Scope (project):** The agreed boundaries of the work to be delivered.
- **Scope creep:** Expansion of work beyond agreed boundaries without appropriate reassessment.
- **Estimate:** A prediction of the time, cost, or effort required for work.
- **Dependency (project):** Work, information, or a decision that must be available for another task to proceed.
- **Blocker:** A condition preventing work from progressing.
- **Deliverable:** A tangible outcome agreed as part of an engagement.
- **Implementation:** Turning an agreed design or requirement into working software.
- **Maintenance:** Ongoing work to keep software secure, functional, and useful.
- **Support:** Assistance with operating software or resolving user problems.
- **Subscription:** A commercial arrangement providing access or services for an ongoing period under defined terms.
- **Entitlement:** A defined right for a particular account to access a feature or product.
- **Paywall:** An interface or access control that limits certain features or content to eligible paying users.
- **Trial:** A time-limited or otherwise restricted opportunity to evaluate a product.
- **Usage metering:** Recording consumption of measurable resources or services.
- **Quota:** A limit on how much of a resource or capability may be used.
- **Auditability:** The ability to examine evidence and verify that actions or records comply with applicable rules.
- **Traceability:** The ability to connect a requirement, decision, code change, test, and related result.
- **SOW (Statement of Work):** A document defining the agreed services, deliverables, scope, and related engagement terms.
- **TCO (Total Cost of Ownership):** The combined costs of acquiring, building, operating, and maintaining a solution.
- **ROI (Return on Investment):** A measure used to compare the benefit of an investment with its cost.
- **Vendor lock-in:** Dependence on a provider that makes switching to an alternative difficult or costly.
- **Portability:** The ability to move data or software between environments with reasonable effort.
- **Extensibility:** The ability to add capabilities without excessive changes to the existing system.
- **Maintainability:** How easily a system can be understood, corrected, and modified.
- **Interoperability:** The ability of different software systems to exchange information and work together.

## 17. Common distinctions worth remembering

| Often confused | Plain-English distinction |
|---|---|
| React vs. Next.js | React builds interfaces. Next.js is a framework around React that adds application-wide features. |
| Supabase vs. PostgreSQL | PostgreSQL is the database. Supabase provides a platform around it. |
| Firebase Hosting vs. App Hosting | Hosting serves website assets. App Hosting can build and run supported full-stack applications. |
| Authentication vs. authorization | Identity answers who someone is. Authorization answers what they may do. |
| Frontend validation vs. backend validation | Frontend checks help users avoid mistakes. Backend checks enforce requirements regardless of the interface. |
| Migration vs. seeding | Migrations change database structures or data in controlled steps. Seeds introduce initial information. |
| Branch vs. environment | A branch is a line of code development. An environment is a running or configured installation. |
| Commit vs. push vs. merge | Record changes locally, share them remotely, then integrate selected changes. |
| Build vs. deployment vs. release | Prepare the software, make it run somewhere, then make the approved version available. |
| Unit vs. integration vs. E2E test | Check one unit, connected components, or a complete journey. Each provides different evidence. |
| Refactor vs. rewrite | Improve existing internal structure versus replacing a substantial implementation. |
| Async vs. parallel | Work can proceed without waiting for every result; parallel work actually executes simultaneously. |
| Encryption vs. hashing | Encryption can be reversed with the appropriate key. A cryptographic hash is not intended to be decrypted. |
| RAG vs. fine-tuning | RAG supplies retrieved reference information to the model during use. Fine-tuning changes learned model parameters. |
| AI coding agent vs. application AI | An agent may help build the product. Application AI is a feature the product itself provides. |
| MVP vs. prototype | An MVP delivers a defined usable outcome. A prototype primarily explores or validates a proposed design. |
| Bug fix vs. regression | A bug fix corrects a defect. A regression is something that previously worked but was broken by a change. |
| Technical debt vs. necessary complexity | Debt creates avoidable future cost or risk. Necessary complexity supports real requirements. |
| Simple vs. simplistic | A simple solution meets the complete need with minimal unnecessary complexity. A simplistic solution ignores important requirements. |
