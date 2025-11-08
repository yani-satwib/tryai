# Frontend Technical Specification

## Technology Stack
- Next.js 14+
- TypeScript
- React
- Node.js LTS
- Docker

## Architecture
### Project Structure
```
src/
├── components/
│   ├── user/
│   │   ├── UserCard.tsx
│   │   ├── UserForm.tsx
│   │   ├── UserList.tsx
│   │   └── UserDetail.tsx
│   ├── common/
│   │   ├── Avatar.tsx
│   │   ├── Loading.tsx
│   │   └── ErrorBoundary.tsx
│   └── layout/
│       └── Layout.tsx
├── pages/
│   ├── users/
│   │   ├── index.tsx
│   │   ├── new.tsx
│   │   └── [id].tsx
│   └── _app.tsx
├── services/
│   └── api.ts
├── types/
│   └── user.ts
└── utils/
    ├── validation.ts
    └── imageProcessing.ts
```

## Component Specifications

### Pages
1. User List Page (`pages/users/index.tsx`)
   - Grid layout of user cards
   - Pagination (10 users per page)
   - Search by username
   - Add User button
   - Loading states
   - Error handling

2. User Detail Page (`pages/users/[id].tsx`)
   - Full user information display
   - Large avatar display
   - Creation/update timestamps
   - Error state for invalid UUID
   - Loading state

3. Create User Page (`pages/users/new.tsx`)
   - User creation form
   - Avatar upload with preview
   - Client-side validation
   - Success/error feedback
   - Redirect on success

### Components
1. UserCard Component
   - Props:
     ```typescript
     interface UserCardProps {
       id: string;
       username: string;
       avatar: string;
       onClick: (id: string) => void;
     }
     ```

2. UserForm Component
   - Props:
     ```typescript
     interface UserFormProps {
       onSubmit: (data: UserFormData) => Promise<void>;
       isLoading: boolean;
     }
     ```

3. Avatar Component
   - Props:
     ```typescript
     interface AvatarProps {
       src: string;
       alt: string;
       size: 'sm' | 'md' | 'lg';
       fallback?: string;
     }
     ```

## API Integration
### Types
```typescript
interface User {
  id: string;
  username: string;
  avatar: string;
  createdAt: string;
  updatedAt: string;
}

interface CreateUserPayload {
  username: string;
  avatar: string;
}
```

### API Service
```typescript
class UserAPI {
  static async createUser(data: CreateUserPayload): Promise<User>
  static async getUsers(): Promise<User[]>
  static async getUser(id: string): Promise<User>
}
```

## State Management
- React Query for server state
- React Context for UI state
- Local storage for user preferences

## Error Handling
- Custom error boundary
- Toast notifications for API errors
- Form validation errors
- Network error states

## Image Processing
- Client-side image resizing
- Base64 encoding
- File type validation
- Size limits (max 5MB)

## Performance Considerations
- Image optimization
- Lazy loading components
- API response caching
- Debounced search
- Virtualized lists for large datasets

## Testing Strategy
- Jest for unit tests
- React Testing Library for component tests
- Cypress for E2E tests
- Test coverage requirements: 80%

## Docker Configuration
```dockerfile
FROM node:20-alpine
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
RUN npm run build
EXPOSE 3000
CMD ["npm", "start"]
```

## Environment Variables
```
NEXT_PUBLIC_API_URL=http://localhost:8080/api/v1
NEXT_PUBLIC_IMAGE_MAX_SIZE=5242880
```
